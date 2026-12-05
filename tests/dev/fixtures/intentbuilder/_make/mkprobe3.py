"""mkprobe3.py OUTDIR: custom unsupported reasons on parameters"""
import plistlib, sys, os
out = sys.argv[1]; os.makedirs(out, exist_ok=True)
R = lambda *cs: [{"INIntentParameterUnsupportedReasonCode": c, "INIntentParameterUnsupportedReasonFormatString": f"no {c}"} for c in cs]
def P(name, t, **kw):
    d = {"INIntentParameterName": name, "INIntentParameterType": t, "INIntentParameterSupportsResolution": True}
    d.update({f"INIntentParameter{k}": v for k, v in kw.items()})
    return d
ps = [P("s", "String", UnsupportedReasons=R("tooLong", "bad")), P("sm", "String", SupportsMultipleValues=True, UnsupportedReasons=R("one")),
      P("i", "Integer", UnsupportedReasons=R("custom1", "negativeNumbersNotSupported")), P("i2", "Integer", UnsupportedReasons=[]),
      P("b", "Boolean", UnsupportedReasons=R("nope")), P("o", "Object", ObjectType="Thing", UnsupportedReasons=R("gone")),
      P("e", "Integer", EnumType="Mode", UnsupportedReasons=R("never")), P("d", "Date", UnsupportedReasons=R("past")),
      P("dist", "Distance", UnsupportedReasons=R("far")), P("nores", "String", SupportsResolution=False, UnsupportedReasons=R("x"))]
d = {"INIntentDefinitionModelVersion": "1.2", "INIntentDefinitionNamespace": "PRB",
     "INIntents": [{"INIntentName": "Reasons", "INIntentType": "Custom", "INIntentParameters": ps,
                    "INIntentResponse": {"INIntentResponseCodes": [{"INIntentResponseCodeName": "success", "INIntentResponseCodeSuccess": True}, {"INIntentResponseCodeName": "failure"}]}}],
     "INTypes": [{"INTypeName": "Thing", "INTypeProperties": []}],
     "INEnums": [{"INEnumName": "Mode", "INEnumGeneratesHeader": True, "INEnumValues": [{"INEnumValueName": "unknown"}]}]}
plistlib.dump(d, open(f"{out}/reasons12.intentdefinition", "wb"))
