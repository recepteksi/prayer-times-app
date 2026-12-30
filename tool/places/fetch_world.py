"""Fetches Diyanet's place lists of every country into <work>/raw, one request
a second; run again, it goes on where it stopped. See build_world.py.

Usage: python3 -I tool/places/fetch_world.py <work>
"""
import json,os,re,time,urllib.request,sys
S=sys.argv[1]; H='https://namazvakitleri.diyanet.gov.tr'
def get(p,name):
    f=f'{S}/raw/{name}'
    if os.path.exists(f): return open(f,encoding='utf8').read()
    time.sleep(1.2)
    r=urllib.request.urlopen(urllib.request.Request(H+p,headers={'User-Agent':'Mozilla/5.0 (Linux; Android TV) PrayerTimesTV'}),timeout=40)
    if r.status!=200: sys.exit(f'stop: {r.status} {p}')
    t=r.read().decode('utf8'); open(f,'w',encoding='utf8').write(t); return t
def names(lang):
    h=get(f'/{lang}',f'home-{lang}.html')
    m=re.search(r'<select[^>]*country-select[^>]*>(.*?)</select>',h,re.S)
    return re.findall(r'<option[^>]*value="(\d+)"[^>]*>([^<]+)',m.group(1))
tr=names('tr-TR'); en=dict(names('en-US')); print(len(tr),len(en),flush=True)
n=0
for i,_ in tr:
    if i=='2': continue
    d=json.loads(get(f'/en-US/home/GetRegList?ChangeType=country&CountryId={i}&Culture=en-US',f'c{i}.json'))
    states=d.get('StateList') or []
    if len(states)>1:
        for s in states:
            e=json.loads(get(f"/en-US/home/GetRegList?ChangeType=state&CountryId={i}&StateId={s['SehirID']}&Culture=en-US",f"s{i}-{s['SehirID']}.json"))
            n+=len(e.get('StateRegionList') or [])
    else: n+=len(d.get('StateRegionList') or [])
print('places',n)
