"""Calendar calculations. Local floating dates, compatible with the Plasma widget."""
from __future__ import annotations
import calendar
import bisect
import heapq
import copy
import datetime as dt
import hashlib
import json
import unicodedata
import uuid
import re

MAX_EVENTS = 10_000
MAX_ATTACHMENT_BYTES=10*1024*1024
MAX_ATTACHMENT_TOTAL=100*1024*1024

def validate_attachments(items):
    if not isinstance(items,list) or len(items)>10:raise ValueError('Attach up to 10 files per task.')
    ids=set()
    for item in items:
        if not isinstance(item,dict) or set(item)!={'id','name','size'}:raise ValueError('Invalid attachment metadata.')
        ident=item['id'];name=item['name'];size=item['size']
        if not isinstance(ident,str) or len(ident)!=64 or any(c not in '0123456789abcdef' for c in ident) or ident in ids:raise ValueError('Invalid or duplicate attachment.')
        if not isinstance(name,str) or not name.strip() or len(name)>255 or name in ['.','..'] or any(c in name for c in '/\\') or any(ord(c)<32 or ord(c)==127 for c in name):raise ValueError('Invalid attachment filename.')
        if type(size) is not int or not 0<=size<=MAX_ATTACHMENT_BYTES:raise ValueError('Each attachment may be up to 10 MiB.')
        ids.add(ident)
    return items

CATEGORIES = ["Personal", "Work", "Important", "Leisure"]
COLORS = ['#7ceafa', '#6edfc2', '#ffbd83', '#f49ac4']
WEEKDAYS = ['Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday']
GERMAN_WEEKDAYS = ['Montag','Dienstag','Mittwoch','Donnerstag','Freitag','Samstag','Sonntag']
MONTHS = ['January','February','March','April','May','June','July','August','September','October','November','December']
GERMAN_MONTHS = ['Januar','Februar','März','April','Mai','Juni','Juli','August','September','Oktober','November','Dezember']

def parse(value):
    if not isinstance(value,str) or not re.fullmatch(r'[1-9]\d{3}-\d{2}-\d{2}',value):raise ValueError("Enter the date as YYYY-MM-DD.")
    return dt.date.fromisoformat(value)

def normalize(s):
    return ''.join(c for c in unicodedata.normalize('NFD', str(s).casefold()) if not unicodedata.combining(c))

def fingerprint(value):
    return hashlib.sha256(json.dumps(value, sort_keys=True, ensure_ascii=False, separators=(',', ':')).encode()).hexdigest()

def is_undated(e):
    return e.get("task") is True and e.get("date")=="" and e.get("time")==""

def validate_color(value):
    if not isinstance(value,str) or not re.fullmatch(r'#[0-9a-fA-F]{6}',value):
        raise ValueError("Use a six-digit HEX color such as #2796BF.")

def validate_calendar(name):
    if not isinstance(name,str) or not 1<=len(name)<=48 or name.strip()!=name or not name.isprintable():
        raise ValueError("Enter a calendar name of 1–48 printable characters.")

def validate_breaks(event):
    # Offsets travel with the event when moving a block or one occurrence.
    pauses = event.get('breaks', [])
    if not isinstance(pauses, list) or (pauses and (event['allDay'] or not event['time'])):
        raise ValueError('Breaks require a timed entry.')
    end = 0
    for pause in pauses:
        if not isinstance(pause, dict) or set(pause) != {'offset', 'minutes'}:
            raise ValueError('Invalid break.')
        start, length = pause['offset'], pause['minutes']
        if type(start) is not int or type(length) is not int or start < max(1,end) or length < 1:
            raise ValueError('Breaks must be ordered and cannot overlap.')
        end = start + length
        if end >= event['minutes']:
            raise ValueError('Breaks must be inside the event.')

def validate(events):
    if not isinstance(events,list) or len(events)>MAX_EVENTS:
        raise ValueError("The calendar file contains too many or invalid entries.")
    ids=set()
    for e in events:
        if not isinstance(e,dict):raise ValueError("Invalid entry.")
        if not isinstance(e.get('id'),str) or not e['id'] or len(e['id'])>150 or e['id'] in ids:raise ValueError("Invalid or duplicate event ID.")
        ids.add(e['id'])
        if 'eventColor' in e:validate_color(e['eventColor'])
        if 'calendar' in e:validate_calendar(e['calendar'])
        if 'groupId' in e and (not isinstance(e['groupId'],str) or not 1<=len(e['groupId'])<=150):raise ValueError('Invalid event group.')
        if not isinstance(e.get('title'),str) or not e['title'].strip() or len(e['title'])>200:raise ValueError("Enter a title of up to 200 characters.")
        undated=is_undated(e)
        if undated:
            if e.get('repeat')!='none' or e.get('until')!='' or e.get('allDay') is not False or e.get('reminder',-1)!=-1 or e.get('exceptions',{}):raise ValueError("Undated tasks cannot repeat or have timed reminders.")
        else:
            if not isinstance(e.get('date'),str) or len(e['date'])!=10 or parse(e['date']).isoformat()!=e['date']:raise ValueError("Invalid date.")
            if not isinstance(e.get('time'),str) or len(e['time'])!=5 or dt.time.fromisoformat(e['time']).isoformat(timespec='minutes')!=e['time']:raise ValueError("Invalid time.")
        if type(e.get('minutes')) is not int or not 5<=e['minutes']<=1440:raise ValueError('Duration must be between 5 and 1440 minutes.')
        if 'breaks' in e:validate_breaks(e)
        if e.get('repeat') not in ['none','daily','weekly','monthly','yearly']:raise ValueError("Invalid repeat setting.")
        if 'weekdays' in e:
            days=e['weekdays']
            if e['repeat']!='weekly' or not isinstance(days,list) or not 1<=len(days)<=7 or any(type(day) is not int or not 0<=day<=6 for day in days) or len(set(days))!=len(days):raise ValueError("Choose at least one valid weekday for a weekly repeat.")
        if not isinstance(e.get('until'),str) or (e['until'] and (len(e['until'])!=10 or parse(e['until']).isoformat()!=e['until'] or parse(e['until'])<parse(e['date']))):raise ValueError("Invalid repeat end date.")
        if any(type(e.get(k)) is not bool for k in ('allDay','task','done')):raise ValueError("Invalid event status.")
        if type(e.get('category')) is not int or not 0<=e['category']<4:raise ValueError("Invalid category.")
        if any(not isinstance(e.get(k),str) or len(e[k])>limit for k,limit in [('location',500),('notes',10000)]):raise ValueError('Location or notes are invalid or too long.')
        if 'reminder' in e and (type(e['reminder']) is not int or e['reminder'] not in [-1,0,5,10,30,60,1440]):raise ValueError("Invalid reminder.")
        if type(e.get('priority',0)) is not int or not 0<=e.get('priority',0)<=3:raise ValueError("Invalid task priority.")
        if not isinstance(e.get('project',''),str) or len(e.get('project',''))>80 or e.get('project','')=='*':raise ValueError("Project names can contain up to 80 characters.")
        checklist=e.get('checklist',[])
        validate_attachments(e.get('attachments',[]))
        if not isinstance(checklist,list) or len(checklist)>100:raise ValueError("A checklist can contain up to 100 steps.")
        step_ids=set()
        for item in checklist:
            if not isinstance(item,dict) or not isinstance(item.get('id'),str) or not 0<len(item['id'])<=150 or item['id'] in step_ids:raise ValueError("Invalid or duplicate checklist step ID.")
            step_ids.add(item['id'])
            if not isinstance(item.get('title'),str) or not item['title'].strip() or len(item['title'])>200 or type(item.get('done')) is not bool:raise ValueError("Each checklist step needs a title of up to 200 characters and a completion state.")
        exceptions=e.get('exceptions',{})
        if not isinstance(exceptions,dict):raise ValueError("Invalid repeat exceptions.")
        for date,v in exceptions.items():
            if parse(date).isoformat()!=date:raise ValueError("Invalid exception date.")
            if not isinstance(v,dict) or v.get('cancelled') is not True:raise ValueError("Invalid repeat exception.")
    return events

def occurs(e,day):
    if is_undated(e):return False
    s=day.isoformat(); start=parse(e['date'])
    if s<e['date'] or e['until'] and s>e['until'] or e.get('exceptions',{}).get(s,{}).get('cancelled'):return False
    repeat=e['repeat']
    return (s==e['date'] if repeat=='none' else True if repeat=='daily' else day.weekday() in e.get('weekdays',[start.weekday()]) if repeat=='weekly' else day.day==start.day if repeat=='monthly' else (day.month,day.day)==(start.month,start.day))

def next_occurrence(e,day):
    if is_undated(e):return None
    start=max(day,parse(e['date']))
    # At most eight years to the next possible leap-day recurrence; skip finite exceptions too.
    limit=366*9+len(e.get('exceptions',{}))*366
    if e['repeat']=='none':return parse(e['date']) if occurs(e,parse(e['date'])) and e['date']>=day.isoformat() else None
    for n in range(min(limit,(dt.date.max-start).days+1)):
        candidate=start+dt.timedelta(days=n)
        if e['until'] and candidate.isoformat()>e['until']:return None
        if occurs(e,candidate):return candidate
    return None

def representative(e,today):
    if is_undated(e):return None
    found=next_occurrence(e,today)
    if found:return found
    end=min(today,parse(e['until'])) if e['until'] else today
    if e['repeat']=='none':return parse(e['date']) if occurs(e,parse(e['date'])) else None
    # For ended series, the last occurrence is close to the end (except yearly leap dates).
    for n in range(min(366*9+len(e.get('exceptions',{}))*366,max(0,(end-parse(e['date'])).days+1))):
        candidate=end-dt.timedelta(days=n)
        if candidate.isoformat()<e['date']:return None
        if occurs(e,candidate):return candidate
    return None

def kind_matches(e,kind):
    return kind=='all' or kind=='events' and not e['task'] or kind=='tasks' and e['task'] or kind=='open' and e['task'] and not e['done'] or kind=='done' and e['task'] and e['done']

def occurrence(e,day):
    minute=0 if is_undated(e) else int(e['time'][:2])*60+int(e['time'][3:])
    return dict(event=copy.deepcopy(e),id=e['id'],date=day.isoformat() if day else '',unscheduled=is_undated(e),title=e['title'],time=e['time'],minutes=e['minutes'],start=minute,end=minute+e['minutes'],allDay=e['allDay'],task=e['task'],done=e['done'],color=COLORS[e['category']],location=e['location'],repeated=e['repeat']!='none',fingerprint=fingerprint(e),conflict=False,lane=0,lanes=1,occurrenceDate=day.isoformat() if day else '',carry=False,segmentMinutes=e['minutes'],nested=False,hasNested=False,parentId='',parentTitle='',parentStart=0,parentEnd=1440,nestedLane=0,nestedLanes=1,priority=e.get('priority',0),project=e.get('project',''),checklist=copy.deepcopy(e.get('checklist',[])),checklistDone=sum(item['done'] for item in e.get('checklist',[])))

def instances(events,start,days,kind='all',category=-1):
    result=[]
    if days <= 0:return result
    # Filter once for the whole window, retaining the previous day for overnight events.
    first = dt.date.fromordinal(max(1, start.toordinal()-1)).isoformat()
    last = dt.date.fromordinal(min(dt.date.max.toordinal(), start.toordinal()+days-1)).isoformat()
    candidates = [e for e in events if e['date'] and e['date'] <= last
                  and (e['date'] >= first if e['repeat']=='none' else not e['until'] or e['until'] >= first)
                  and (category<0 or e['category']==category) and kind_matches(e,kind)]
    for n in range(-1,days):
        ordinal=start.toordinal()+n
        if not 1<=ordinal<=dt.date.max.toordinal():continue
        day=dt.date.fromordinal(ordinal)
        for e in candidates:
            if not occurs(e,day):continue
            v=occurrence(e,day)
            if n>=0:
                v['segmentMinutes']=min(e['minutes'],1440-v['start'])
                v['end']=v['start']+v['segmentMinutes']
                result.append(v)
            if not e['allDay'] and v['start']+e['minutes']>1440 and n+1<days and day<dt.date.max:
                carry=occurrence(e,day)
                carry.update(date=(day+dt.timedelta(days=1)).isoformat(),time='00:00',start=0,end=v['start']+e['minutes']-1440,carry=True,segmentMinutes=v['start']+e['minutes']-1440)
                result.append(carry)
    result.sort(key=lambda v:(v['date'],not v['allDay'],v['start'],v['title'].casefold()))
    # Visual intervals include the minimum card height (20px + 4px gap at 66px/hour).
    # Conflict badges still describe real time overlaps, not visual padding.
    daily={}
    for v in result:
        v['laneSpan']=1
        if not v['allDay'] and not (v['task'] and v['done']):
            v['layoutEnd']=min(1440,max(v['end'],v['start']+24))
            daily.setdefault(v['date'],[]).append(v)
    def assign(group):
        active=[];available=[];lane_count=0
        for v in group:
            while active and active[0][0]<=v['start']:
                _,lane=heapq.heappop(active);heapq.heappush(available,lane)
            if available:lane=heapq.heappop(available)
            else:lane=lane_count;lane_count+=1
            v['lane']=lane;heapq.heappush(active,(v['layoutEnd'],lane))
        lanes=[[] for _ in range(lane_count)]
        for v in group:lanes[v['lane']].append(v)
        starts=[[v['start'] for v in lane] for lane in lanes]
        for v in group:
            v['lanes']=max(1,lane_count)
            for lane in range(v['lane']+1,lane_count):
                last=bisect.bisect_left(starts[lane],v['layoutEnd'])-1
                if last>=0 and lanes[lane][last]['layoutEnd']>v['start']:break
                v['laneSpan']+=1
    def relation(v):
        event=v['event']
        return ('group',event['groupId']) if event.get('groupId') and not event['task'] and event['repeat']=='none' else ('event',event['id'])
    def mark_conflicts(entries):
        # Two strongest distinct groups suffice to find an external interval.
        # Both passes are linear; group members never conflict with each other.
        for reverse in (False,True):
            leaders=[]
            for v in (reversed(entries) if reverse else entries):
                key=relation(v)
                if any(other!=key and (score>-v['end'] if reverse else score>v['start']) for score,other in leaders):v['conflict']=True
                score=-v['start'] if reverse else v['end']
                previous=next((score for score,other in leaders if other==key),score)
                leaders=[item for item in leaders if item[1]!=key]
                leaders.append((max(score,previous),key));leaders.sort(reverse=True);leaders=leaders[:2]
    for entries in daily.values():
        mark_conflicts(entries)
        linked={}
        for v in entries:
            if relation(v)[0]=='group':linked.setdefault(relation(v),[]).append(v)
        nested=[]
        for members in linked.values():
            if len(members)<2:continue
            # Only a true containing interval becomes a background card.
            parent=max(members,key=lambda v:(v['end']-v['start'],-v['start'],v['id']))
            children=[v for v in members if v is not parent]
            if parent['segmentMinutes']<90 or not all(parent['start']<=v['start'] and parent['end']>=v['end'] and (parent['start']<v['start'] or parent['end']>v['end']) for v in children):continue
            parent['hasNested']=True
            # Imported groups may have several simultaneous children.
            assign(children)
            for child in children:
                child.update(nested=True,parentId=parent['id'],parentTitle=parent['title'],parentStart=parent['start'],parentEnd=parent['end'],nestedLane=child['lane'],nestedLanes=child['lanes'])
                nested.append((child,parent))
        group=[];group_end=-1
        for v in entries:
            if v['nested']:continue
            if group and v['start']>=group_end:
                assign(group);group=[];group_end=-1
            group.append(v);group_end=max(group_end,v['layoutEnd'])
        assign(group)
        for child,parent in nested:
            child.update(lane=parent['lane'],lanes=parent['lanes'],laneSpan=parent['laneSpan'])
    return result

def date_hints(text,today):
    q=normalize(text).strip();result=[]
    if not q:return result
    def put(day,label,kind='day'):
        if not 1000<=day.year<=9999:return
        if all(v['date']!=day.isoformat() for v in result):result.append({'date':day.isoformat(),'label':label,'kind':kind})
    for name,offset in [('today',0),('tomorrow',1),('day after tomorrow',2),('heute',0),('morgen',1),('ubermorgen',2)]:
        if name.startswith(q):
            try:put(today+dt.timedelta(days=offset),['Today','Tomorrow','Day after tomorrow'][offset])
            except OverflowError:pass
    try:
        if len(q)==10:put(parse(q),"Go to date")
    except ValueError:pass
    m=re.fullmatch(r'(\d{1,2})\.(\d{1,2})(?:\.(\d{4})?)?',q)
    if m:
        try:put(dt.date(int(m[3] or today.year),int(m[2]),int(m[1])),"Go to date")
        except ValueError:pass
    if len(q)>=2:
        for names in [WEEKDAYS,GERMAN_WEEKDAYS]:
            for i,name in enumerate(names):
                if normalize(name).startswith(q):
                    try:put(today+dt.timedelta(days=(i-today.weekday())%7),WEEKDAYS[i])
                    except OverflowError:pass
        for names in [MONTHS,GERMAN_MONTHS]:
            for i,name in enumerate(names,1):
                year=today.year+(i<today.month)
                if normalize(name).startswith(q) and year<=9999:put(dt.date(year,i,1),MONTHS[i-1],'month')
    return result[:3]

def search(events,text,today,kind='all',category=-1):
    tokens=normalize(text).split(); out=[];hints=[h for token in tokens for h in date_hints(token,today)]
    relative_offsets={'today':0,'heute':0,'tomorrow':1,'morgen':1,'day after tomorrow':2,'ubermorgen':2}
    offset=relative_offsets.get(normalize(text).strip())
    try:relative_target=today+dt.timedelta(days=offset) if offset is not None else None
    except OverflowError:return []
    explicit_hints=date_hints(text,today) if re.fullmatch(r'(?:[1-9]\d{3}-\d{2}-\d{2}|\d{1,2}\.\d{1,2}(?:\.\d{4})?\.?)',text.strip()) else []
    exact_target=relative_target or (parse(explicit_hints[0]['date']) if explicit_hints else None)
    for e in events:
        if (category>=0 and e['category']!=category) or not kind_matches(e,kind):continue
        if is_undated(e):
            if exact_target:continue
            if all(t in normalize(e['title']+' '+e['location']+' '+e['notes']+' '+e.get('project','')+' '+' '.join(item['title'] for item in e.get('checklist',[]))+' '+' '.join(item['name'] for item in e.get('attachments',[]))) for t in tokens):out.append(occurrence(e,None))
            continue
        if exact_target and not occurs(e,exact_target):continue
        day=exact_target or representative(e,today)
        for hint in ([] if exact_target else hints):
            target=next_occurrence(e,parse(hint['date'])) if hint['kind']=='month' else parse(hint['date']) if occurs(e,parse(hint['date'])) else None
            if target and (hint['kind']!='month' or target.strftime('%Y-%m')==hint['date'][:7]):day=target;break
        if not day:continue
        distance=(day-today).days
        relative={0:'today heute',1:'tomorrow morgen',2:'day after tomorrow übermorgen'}.get(distance,'')
        words=' '.join([relative,e['title'],e['location'],e['notes'],e.get('project',''),' '.join(item['title'] for item in e.get('checklist',[]))+' '+' '.join(item['name'] for item in e.get('attachments',[])),day.isoformat(),parse(e['date']).isoformat(),WEEKDAYS[day.weekday()],MONTHS[day.month-1],GERMAN_WEEKDAYS[day.weekday()],GERMAN_MONTHS[day.month-1],day.strftime('%d.%m.%Y')])
        if not all(t in normalize(words) for t in tokens):continue
        out.append(occurrence(e,day))
    q=normalize(text)
    out.sort(key=lambda v:(0 if normalize(v['title'])==q else 1 if normalize(v['title']).startswith(q) else 2, not v['unscheduled'], bool(v['date']) and v['date']<today.isoformat(), abs((parse(v['date'])-today).days) if v['date'] else 0,v['time']))
    return out

def planning_floor(now):
    # Any elapsed part of the current minute makes its start unavailable.
    minute=now.hour*60+now.minute+bool(now.second or now.microsecond)
    return ((minute+14)//15)*15

def free_slots(events,day,minutes,exclude_id='',exclude_date='',limit=3):
    if not 5<=minutes<=1440:return []
    # Include yesterday's carry-over and all-day busy entries.
    busy=[]
    day0=dt.datetime.combine(day,dt.time())
    planning=copy.deepcopy(events)
    for e in planning:
        if e['id']==exclude_id and e['date']:e.setdefault('exceptions',{})[exclude_date or e['date']]={'cancelled':True}
    for v in instances([e for e in planning if not (e['task'] and e['done'])],day-dt.timedelta(days=1),2):
        start=dt.datetime.combine(parse(v['date']),dt.time())+dt.timedelta(minutes=0 if v['allDay'] else v['start'])
        end=start+dt.timedelta(minutes=1440 if v['allDay'] else v['segmentMinutes'])
        left=(start-day0).total_seconds()/60;right=(end-day0).total_seconds()/60
        if left<18*60 and right>9*60:busy.append((left,right))
    slots=[]; now=dt.datetime.now(); lower=9*60
    if day==now.date():lower=max(lower,planning_floor(now))
    minute=lower
    while minute+minutes<=18*60 and len(slots)<limit:
        if all(not(minute<right and left<minute+minutes) for left,right in busy):
            slots.append({'date':day.isoformat(),'time':f'{minute//60:02d}:{minute%60:02d}','minute':minute,'minutes':minutes});minute+=max(minutes,15)
        else:minute+=15
    return slots

def slot_available(events,day,minutes,minute,exclude_id='',exclude_date=''):
    """Validate an exact proposed interval, independently of suggestion spacing."""
    now=dt.datetime.now()
    if day<now.date() or not 5<=minutes<=1440 or minute<9*60 or minute+minutes>18*60:return False
    if day==now.date() and minute<planning_floor(now):return False
    planning=copy.deepcopy(events)
    for e in planning:
        if e['id']==exclude_id and e['date']:e.setdefault('exceptions',{})[exclude_date or e['date']]={'cancelled':True}
    for v in instances([e for e in planning if not(e['task'] and e['done'])],day,1):
        start=0 if v['allDay'] else v['start']
        end=1440 if v['allDay'] else start+v['segmentMinutes']
        if minute<end and start<minute+minutes:return False
    return True

def escape_ics(s):return str(s).replace('\\','\\\\').replace('\n','\\n').replace(';','\\;').replace(',','\\,').replace('\r','')
def export_ics(events):
    lines=['BEGIN:VCALENDAR','VERSION:2.0','PRODID:-//Lyven Calendar//EN','CALSCALE:GREGORIAN']
    for e in events:
        if e['task']:continue
        try:
            first=parse(e['date'])
            if e['repeat']=='weekly' and 'weekdays' in e:
                first+=dt.timedelta(days=min((day-first.weekday())%7 for day in e['weekdays']))
                if e['until'] and first.isoformat()>e['until']:continue
            start=dt.datetime.combine(first,dt.time.fromisoformat(e['time']))
            end=start+(dt.timedelta(days=1) if e['allDay'] else dt.timedelta(minutes=e['minutes']))
        except OverflowError as error:
            raise ValueError('Cannot export "'+e['title']+'": event dates, including the end, must stay within years 1000–9999.') from error
        lines+=['BEGIN:VEVENT','UID:'+e['id']+'@liquid-glass-calendar','DTSTAMP:'+dt.datetime.now(dt.timezone.utc).strftime('%Y%m%dT%H%M%SZ')]
        if e['allDay']:lines+=['DTSTART;VALUE=DATE:'+start.strftime('%Y%m%d'),'DTEND;VALUE=DATE:'+end.strftime('%Y%m%d')]
        else:lines+=['DTSTART:'+start.strftime('%Y%m%dT%H%M%S'),'DTEND:'+end.strftime('%Y%m%dT%H%M%S')]
        if e['repeat']!='none':lines+=['RRULE:FREQ='+e['repeat'].upper()+(';BYDAY='+','.join(['MO','TU','WE','TH','FR','SA','SU'][day] for day in sorted(e['weekdays'])) if e['repeat']=='weekly' and 'weekdays' in e else '')+(';UNTIL='+e['until'].replace('-','')+('' if e['allDay'] else 'T235959') if e['until'] else '')]
        for date in e.get('exceptions',{}):
            lines.append(('EXDATE;VALUE=DATE:'+date.replace('-','')) if e['allDay'] else 'EXDATE:'+date.replace('-','')+'T'+e['time'].replace(':','')+'00')
        lines+=['SUMMARY:'+escape_ics(e['title']),'LOCATION:'+escape_ics(e['location']),'DESCRIPTION:'+escape_ics(e['notes']),'END:VEVENT']
    lines+=['END:VCALENDAR']
    # RFC 5545 physical lines: at most 75 UTF-8 octets, continuation starts with a space.
    folded=[]
    for line in lines:
        chunk=''
        for char in line:
            if len((chunk+char).encode())>75:folded.append(chunk);chunk=' '
            chunk+=char
        folded.append(chunk)
    return '\r\n'.join(folded)+'\r\n'

# Creation helpers are deterministic, offline and independent of Qt.
TEMPLATE_FIELDS=('title','time','minutes','allDay','category','location','notes','reminder')

def new_event(day):
    return dict(id=uuid.uuid4().hex,title='',date=day.isoformat(),time='09:00',minutes=60,allDay=False,task=False,done=False,repeat='none',until='',category=0,location='',notes='',reminder=10)

def quick_entry(text,today,default_date=None):
    """Parse explicit dates/times; return a draft for review, never write it."""
    if not isinstance(text,str) or not text.strip() or len(text)>500:raise ValueError('Enter an event of up to 500 characters.')
    remaining=text.strip();draft=new_event(default_date or today)
    def take(pattern):
        nonlocal remaining
        matches=list(re.finditer(pattern,remaining,re.I))
        if len(matches)>1:raise ValueError('Several dates, times or durations were found. Use one of each.')
        if not matches:return None
        m=matches[0];remaining=remaining[:m.start()]+' '+remaining[m.end():];return m
    duration=take(r'(?<!\w)(?:for|für|fuer)\s+(\d+)\s*(minutes?|mins?|minuten?|m|hours?|stunden?|h)\b')
    if duration:
        draft['minutes']=int(duration[1])*(60 if duration[2].lower().startswith(('h','stund')) else 1)
        if not 5<=draft['minutes']<=1440:raise ValueError('Duration must be between 5 and 1440 minutes.')
    names=sorted(['day after tomorrow','today','tomorrow','heute','morgen','übermorgen','uebermorgen']+WEEKDAYS+GERMAN_WEEKDAYS,key=len,reverse=True)
    date_match=take(r'(?<!\w)(?:on\s+|am\s+)?(?P<date>\d{4}-\d{2}-\d{2}|\d{1,2}\.\d{1,2}\.(?:\d{4})?|'+ '|'.join(map(re.escape,names))+r')(?!\w)')
    if date_match:
        token=date_match['date'];q=normalize(token)
        if re.fullmatch(r'\d{4}-\d{2}-\d{2}',token):day=parse(token)
        elif re.fullmatch(r'\d{1,2}\.\d{1,2}\.(?:\d{4})?',token):
            parts=token.split('.');day=dt.date(int(parts[2] or today.year),int(parts[1]),int(parts[0]))
        elif q in ['today','heute']:day=today
        elif q in ['tomorrow','morgen']:day=today+dt.timedelta(days=1)
        elif q in ['day after tomorrow','ubermorgen','uebermorgen']:day=today+dt.timedelta(days=2)
        else:
            weekdays={normalize(name):i for nameset in [WEEKDAYS,GERMAN_WEEKDAYS] for i,name in enumerate(nameset)}
            day=today+dt.timedelta(days=(weekdays[q]-today.weekday())%7)
        draft['date']=day.isoformat()
    interval=take(r'(?<!\w)(?:(?:from|von|at|um)\s+)?(\d{1,2}):(\d{2})\s*(?:[-–—]|bis|to)\s*(\d{1,2}):(\d{2})(?![\w:])')
    if interval:
        if duration:raise ValueError('Choose an end time or a duration.')
        h,m,end_h,end_m=map(int,interval.groups())
        if max(h,end_h)>23 or max(m,end_m)>59:raise ValueError('Use valid times, e.g. 09:30–11:00.')
        draft['time']=f'{h:02d}:{m:02d}'
        draft['minutes']=((end_h-h)*60+end_m-m)%1440 or 1440
        if draft['minutes']<5:raise ValueError('Choose an end at least 5 minutes after the start.')
    clock=take(r'(?<!\w)(?:(?:at|um)\s+)?(?:(?P<ampmh>\d{1,2})(?::(?P<ampmm>\d{2}))?\s*(?P<period>am|pm)|(?P<hour>\d{1,2}):(?P<minute>\d{2})|(?P<uhr>\d{1,2})\s*Uhr)(?!\w)')
    if clock:
        if interval:raise ValueError('Use one time range per event.')
        hour=int(clock['ampmh'] or clock['hour'] or clock['uhr']);minute=int(clock['ampmm'] or clock['minute'] or 0)
        if clock['period']:
            if not 1<=hour<=12:raise ValueError('Use 1–12 with am/pm.')
            hour=hour%12+(12 if clock['period'].lower()=='pm' else 0)
        if not 0<=hour<=23 or not 0<=minute<=59:raise ValueError('Use a valid time, e.g. 15:00.')
        draft['time']=f'{hour:02d}:{minute:02d}'
    all_day=take(r'(?<!\w)(all day|ganztägig|ganztaegig)(?!\w)')
    if all_day:
        if clock or interval:raise ValueError('Choose either all day or a start time.')
        draft['allDay']=True
    # Recognizable but incomplete input must not silently become a different event.
    if re.search(r'(?<!\w)(?:at|um)\s+\d|\d{1,2}:\d|\b(?:for|für|fuer)\s+\d',remaining,re.I):raise ValueError('Check the time or duration. Try “tomorrow 15:00 Dentist for 45m”.')
    draft['title']=' '.join(remaining.split()).strip(' ,;')
    validate([draft]);return draft

def template_from_event(name,event,ident=None):
    if not isinstance(name,str) or not name.strip() or len(name.strip())>80:raise ValueError('Enter a template name of 1–80 characters.')
    validate([event])
    if event['task']:raise ValueError('Templates currently support events. Tasks stay in the task editor.')
    defaults={key:copy.deepcopy(event.get(key,10 if key=='reminder' else None)) for key in TEMPLATE_FIELDS}
    if event.get('breaks'):defaults['breaks']=copy.deepcopy(event['breaks'])
    return dict(id=ident or uuid.uuid4().hex,name=name.strip(),event=defaults)

def event_from_template(template,day):
    draft=new_event(day);draft.update(copy.deepcopy(template['event']));validate([draft]);return draft

def validate_templates(templates):
    if not isinstance(templates,list) or len(templates)>50:raise ValueError('You can store up to 50 event templates.')
    ids=set()
    for t in templates:
        if not isinstance(t,dict) or set(t)!= {'id','name','event'}:raise ValueError('Invalid template.')
        if not isinstance(t['id'],str) or not 0<len(t['id'])<=150 or t['id'] in ids:raise ValueError('Invalid template ID.')
        ids.add(t['id'])
        if not isinstance(t['name'],str) or not t['name'].strip() or len(t['name'])>80:raise ValueError('Invalid template name.')
        if not isinstance(t['event'],dict) or set(t['event'])-{'breaks'}!=set(TEMPLATE_FIELDS):raise ValueError('Invalid template fields.')
        event_from_template(t,dt.date(2000,1,1))
    return templates


def occurrence_draft(event,date,ident=None):
    if event['repeat']=='none' or not occurs(event,parse(date)):
        raise ValueError("This occurrence no longer exists.")
    draft=copy.deepcopy(event)
    draft.update(id=ident or uuid.uuid4().hex,date=date,repeat='none',until='',exceptions={},occurrenceOf=event['id'],occurrenceDate=date,originHash=fingerprint(event))
    draft.pop('weekdays',None)
    return draft


def merge_events(first,second):
    """Link two concrete events without combining their independent contents."""
    validate([first,second])
    if any(e['task'] or e['repeat']!='none' or e.get('seriesId') for e in (first,second)):
        raise ValueError("Choose independent events or individual occurrences, not entire series or tasks.")
    if any(e.get('groupId') for e in (first,second)):
        raise ValueError("Unlink the existing group before linking another event.")
    if first['date']!=second['date'] or first['allDay']!=second['allDay']:
        raise ValueError("Choose two events on the same date, both timed or both all-day.")
    if first.get('occurrenceOf') and (first['occurrenceOf'],first.get('occurrenceDate'))==(second.get('occurrenceOf'),second.get('occurrenceDate')):
        raise ValueError("Choose two different event occurrences.")
    group=uuid.uuid4().hex
    return [dict(copy.deepcopy(e),groupId=group) for e in (first,second)]


def clean_groups(events):
    """Keep links only between at least two independent event records."""
    counts={}
    for e in events:
        if e.get('groupId') and not e['task'] and e['repeat']=='none':
            counts[e['groupId']]=counts.get(e['groupId'],0)+1
    result=copy.deepcopy(events)
    for e in result:
        if e.get('groupId') and (e['task'] or e['repeat']!='none' or counts.get(e['groupId'],0)<2):e.pop('groupId',None)
    return result
