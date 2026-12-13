"""Count logged SQL execution duration records; never count AUDIT/checkpoint/vacuum text."""
from pathlib import Path
import re,hashlib,collections
from decimal import Decimal
PATTERN=re.compile(r'^(\d{4}-\d\d-\d\d \d\d:\d\d:\d\d(?:\.\d+)?) .*?\bLOG:\s+duration:\s+(\d+(?:\.\d+)?) ms\s+(statement:|execute [^:]*:)')
def count_snapshot(raw,threshold_ms):
    rows=[]
    for number,line in enumerate(raw.decode('utf8').splitlines(),1):
        m=PATTERN.match(line)
        if m and Decimal(m[2])>=Decimal(str(threshold_ms)):
            db=re.search(r'\bdb=([^, ]*)',line)
            rows.append({'line_number':number,'timestamp_MSK':m[1],'duration_ms':m[2],'kind':m[3],'database':db[1] if db else None,'record_sha256':hashlib.sha256(line.encode()).hexdigest()})
    return rows
if __name__=='__main__':
    import sys,json
    raw=Path(sys.argv[1]).read_bytes()
    print(json.dumps(count_snapshot(raw,sys.argv[2] if len(sys.argv)>2 else 500),ensure_ascii=False,indent=2))
