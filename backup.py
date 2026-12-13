"""Portable JSON backup encoding and validation."""
import base64
import hashlib

from logic import MAX_ATTACHMENT_BYTES, validate
from store import Store

BACKUP_FORMAT = 'liquid-glass-calendar'


def backup_document(store, events):
    refs = store.attachment_refs(events)
    document = {'format': BACKUP_FORMAT, 'version': 2 if refs else 1, 'events': events}
    if refs:
        document['files'] = {
            ident: base64.b64encode(store.attachment_data(ident)).decode('ascii')
            for ident in refs
        }
    return document


def backup_entries(document):
    if (not isinstance(document, dict) or document.get('format') != BACKUP_FORMAT
            or type(document.get('version')) is not int or document['version'] not in (1, 2)):
        raise ValueError('Not a compatible JSON backup.')
    entries = validate(document['events'])
    pending_fields = {'occurrenceOf', 'occurrenceDate', 'originHash'}
    if any(pending_fields.intersection(entry) for entry in entries):
        raise ValueError('A backup must not contain pending series edit commands.')
    return entries


def backup_attachment_files(document, events, check_cancel, progress):
    refs = Store.attachment_refs(events)
    files = document.get('files', {})
    if document['version'] == 1 and refs:
        raise ValueError('This backup contains file references only. Export a complete backup from the desktop app.')
    if not isinstance(files, dict) or files.keys() != refs.keys():
        raise ValueError('The backup is missing attached files or contains unexpected file data.')

    decoded = {}
    max_encoded_bytes = ((MAX_ATTACHMENT_BYTES + 2) // 3) * 4
    for index, (ident, size) in enumerate(refs.items(), start=1):
        check_cancel()
        text = files[ident]
        if not isinstance(text, str) or len(text) > max_encoded_bytes:
            raise ValueError('Invalid attached file data.')
        data = base64.b64decode(text, validate=True)
        if len(data) != size or hashlib.sha256(data).hexdigest() != ident:
            raise ValueError('An attached file failed its integrity check.')
        decoded[ident] = data
        progress(index / len(refs))
    return decoded
