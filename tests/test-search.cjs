const fs=require('fs'),vm=require('vm'),assert=require('node:assert/strict');const c={};vm.createContext(c);vm.runInContext(fs.readFileSync('companion-widget/contents/ui/Calendar.js','utf8'),c);
const today=c.parse('2026-10-28');
const e={id:'one',title:'Zahnarzt Müller',date:'2028-07-03',time:'09:00',minutes:60,allDay:false,task:false,done:false,repeat:'none',until:'',category:0,location:'Berlin Mitte',notes:'Kontrolle'};
const past={...e,id:'past',date:'2023-01-03'}, weekly={...e,id:'weekly',date:'2026-10-07',repeat:'weekly'}, daily={...e,id:'daily',date:'2026-10-01',repeat:'daily'};
const search=(events,q,kind=0)=>c.searchAll(events,q,-1,kind,today);
assert.equal(search([e],'zah')[0].date,'2028-07-03');
assert.equal(search([past],'zah')[0].date,'2023-01-03');
assert.equal(search([e],'mull')[0].event.id,'one');
assert.equal(search([e],'ber kon').length,1);
assert.equal(search([e],'Juli').length,1);
assert.equal(c.key(c.dateSuggestions('nov',today)[0].date),'2026-11-01');
assert.equal(c.key(c.dateSuggestions('mär',today)[0].date),'2027-03-01');
assert.equal(c.key(c.dateSuggestions('don',today)[0].date),'2026-10-29');
assert.equal(c.key(c.dateSuggestions('morgen',today)[0].date),'2026-10-29');
assert.equal(c.key(c.dateSuggestions('überm',today)[0].date),'2026-10-30');
assert.equal(c.key(c.dateSuggestions('3.11',today)[0].date),'2026-11-03');
assert.equal(c.key(c.dateSuggestions('3.11.2028',today)[0].date),'2028-11-03');
assert.equal(c.dateSuggestions('31.02.2027',today).length,0);
assert.equal(search([weekly],'zah')[0].date,'2026-10-28');
assert.equal(search([weekly],'nov')[0].date,'2026-11-04');
assert.equal(search([daily],'morgen zah')[0].date,'2026-10-29');
assert.equal(search([{...weekly,until:'2026-10-20'}],'zah')[0].date,'2026-10-14');
assert.equal(c.key(c.nextOccurrence({...e,date:'2024-02-29',repeat:'yearly'},c.parse('2099-03-01'))),'2104-02-29');
assert.equal(c.key(c.nextOccurrence({...e,date:'2026-01-31',repeat:'monthly'},c.parse('2026-02-01'))),'2026-03-31');
assert.equal(search([{...e,task:true}],'',3).length,1);
assert.equal(search([{...e,task:true,done:true}],'',3).length,0);
assert.equal(search([e],'',2).length,0);
assert.equal(search([{...e,task:true,done:true}],'',4).length,1);
assert.equal(c.instances([{...e,date:'2026-10-28',task:true}],today,1,'',-1,1).length,0);
console.log('24 Such-, Datums-, Serien- und Filterprüfungen bestanden.');
for (const file of ['qml/Calendar.js','companion-widget/contents/ui/Calendar.js']) {
 const x={};vm.createContext(x);vm.runInContext(fs.readFileSync(file,'utf8'),x);
 const now=x.parse('2026-10-28');const series={...weekly,exceptions:{'2026-10-07':{cancelled:true}}};
 for(const q of ['2026-10-07','7.10.2026','7.10'])assert.equal(x.searchAll([series],q,-1,0,now).length,0,file+' '+q);
 for(const q of ['2026-11-04','4.11.2026','4.11'])assert.equal(x.searchAll([series],q,-1,0,now)[0].date,'2026-11-04');
 const undated={...e,task:true,date:'',time:'',repeat:'none',reminder:-1,title:'tomorrow 2026-10-28'};
 for(const q of ['tomorrow','2026-10-28'])assert.equal(x.searchAll([undated],q,-1,0,now).length,0);
}
console.log('Exact-date search excludes cancelled occurrences and undated text matches in app and widget.');

for(const file of ['qml/Calendar.js','companion-widget/contents/ui/Calendar.js']) {
 const x={};vm.createContext(x);vm.runInContext(fs.readFileSync(file,'utf8'),x);
 const boundary={...weekly,date:'9999-12-31',weekdays:[0]};
 assert.equal(x.nextOccurrence(boundary,x.parse('2026-10-28')),null);
 assert.equal(x.searchAll([boundary],'zah',-1,0,x.parse('2026-10-28')).length,0);
 assert.equal(x.occurs({...daily,date:'1000-01-01'},new Date(999,11,31,12)),false);
}

const contract = require('./client-contract.json');
for (const [title, query, expected] of contract.search) {
    const record = {...e, title, location:'', notes:''};
    assert.equal(search([record], query).length === 1, expected, JSON.stringify([title, query]));
}
