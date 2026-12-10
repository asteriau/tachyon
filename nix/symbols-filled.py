import sys
from fontTools.ttLib import TTFont
from fontTools.varLib import instancer

src, out, opsz = sys.argv[1], sys.argv[2], float(sys.argv[3])
font = instancer.instantiateVariableFont(
    TTFont(src),
    {"FILL": 1, "GRAD": 0, "wght": 400, "opsz": opsz},
    overlap=instancer.OverlapMode.REMOVE,
)
family = "Tachyon Symbols Fill %d" % opsz
names = font["name"]
for record in list(names.names):
    if record.nameID in (1, 4, 16):
        names.setName(family, record.nameID, record.platformID, record.platEncID, record.langID)
    elif record.nameID == 6:
        names.setName(family.replace(" ", ""), record.nameID, record.platformID, record.platEncID, record.langID)
    elif record.nameID in (2, 17):
        names.setName("Regular", record.nameID, record.platformID, record.platEncID, record.langID)
for table in ("STAT", "avar"):
    if table in font:
        del font[table]
font.save(out)
