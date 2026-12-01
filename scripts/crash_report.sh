#!/bin/bash
# Prints a summary of the newest Shelf crash reports (last 90 minutes): exception, message, and the top frames of the crashed thread.
# Usage: scripts/crash_report.sh
OUT="$HOME/Documents/shelf-swiftui-book/logs/crash_report.txt"
{
  echo "== date: $(date)"
  for f in $(find ~/Library/Logs/DiagnosticReports -name "Shelf*.ips" -mmin -90 2>/dev/null | head -3); do
    echo "== $f"
    python3 - "$f" <<'PY'
import json,sys
txt=open(sys.argv[1]).read().split('\n',1)
try:
    b=json.loads(txt[1])
except Exception as e:
    print('could not parse', e); sys.exit()
print('exception:',b.get('exception'))
print('termination:',b.get('termination'))
if b.get('asi'): print('asi:',json.dumps(b['asi'])[:600])
imgs=b.get('usedImages',[])
for t in b.get('threads',[]):
    if t.get('triggered'):
        print('crashed thread:',t.get('name') or t.get('queue'))
        for fr in t['frames'][:25]:
            nm=imgs[fr['imageIndex']].get('name') if 'imageIndex' in fr and fr['imageIndex']<len(imgs) else '?'
            print('  ',fr.get('symbol'),'|',nm,'|',fr.get('sourceFile'),fr.get('sourceLine'))
PY
  done
  echo "== done"
} 2>&1 | tee "$OUT"
