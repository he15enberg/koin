import glob, openpyxl
def load(d):
    rows=[]
    for f in sorted(glob.glob(d + "/Bankbox_*.xlsx")):
        ws = openpyxl.load_workbook(f, read_only=True, data_only=True).worksheets[0]
        for r in list(ws.iter_rows(values_only=True))[1:]:
            if r and r[5]:
                rows.append(dict(file=f.split("Bankbox_")[1][:15], sno=int(float(r[0])), dt=r[1], sender=r[2] or "", code=r[3] or "", bank=r[4] or "", body=str(r[5]), read=r[6], sms_id=int(float(r[7])) if r[7] else None))
    return rows
