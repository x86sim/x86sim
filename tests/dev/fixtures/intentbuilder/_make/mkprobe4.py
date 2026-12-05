"""mkprobe4.py OUTDIR: legacy enum order, no model version, enum used only in a response"""
import plistlib, sys, os
out = sys.argv[1]; os.makedirs(out, exist_ok=True)
E = lambda n: {"INEnumName": n, "INEnumValues": [{"INEnumValueName": "unknown"}, {"INEnumValueName": "a", "INEnumValueIndex": 1}]}
def I(name, ps, rs):
    return {"INIntentName": name, "INIntentParameters": ps, "INIntentResponse": {"INIntentResponseParameters": rs, "INIntentResponseCodes": [{"INIntentResponseCodeName": "success", "INIntentResponseCodeSuccess": True}, {"INIntentResponseCodeName": "failure", "INIntentResponseCodeFormatString": "x ${r1} ${r1}"}]}}
ps = [{"INIntentParameterName": "z", "INIntentParameterType": "Integer", "INIntentParameterEnumType": "Zeta", "INIntentParameterSupportsDynamicEnumeration": True, "INIntentParameterConfigurable": True},
      {"INIntentParameterName": "a", "INIntentParameterType": "Integer", "INIntentParameterEnumType": "Alpha"},
      {"INIntentParameterName": "pl", "INIntentParameterType": "Placemark"}]
rs = [{"INIntentResponseParameterName": "r1", "INIntentResponseParameterType": "Integer", "INIntentResponseParameterEnumType": "Mid"},
      {"INIntentResponseParameterName": "r2", "INIntentResponseParameterType": "Integer", "INIntentResponseParameterEnumType": "Alpha"}]
d = {"INIntents": [I("Order", ps, rs), I("Other", [], [])], "INEnums": [E("Alpha"), E("Mid"), E("Zeta"), E("Unused")], "INTypes": []}
plistlib.dump(d, open(f"{out}/order.intentdefinition", "wb"))
