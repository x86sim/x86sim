"""mkprobe2.py OUTDIR: dynamic options and enum header variants"""
import plistlib, sys, os
sys.path.insert(0, os.path.dirname(__file__))
out = sys.argv[1]; os.makedirs(out, exist_ok=True)
def P(name, t, **kw):
    d = {"INIntentParameterName": name, "INIntentParameterType": t}
    d.update({f"INIntentParameter{k}": v for k, v in kw.items()})
    return d
def defn(ver, intents, enums_gh, types=True):
    return {"INIntentDefinitionModelVersion": ver, "INIntentDefinitionNamespace": "PRB", "INIntents": intents,
            "INTypes": [{"INTypeName": "Thing", "INTypeProperties": [{"INTypePropertyDefault": True, "INTypePropertyName": "identifier", "INTypePropertyType": "String"}]}] if types else [],
            "INEnums": [{"INEnumName": "Mode", "INEnumType": "Regular", **({"INEnumGeneratesHeader": True} if enums_gh else {}),
                         "INEnumValues": [{"INEnumValueName": "unknown"}, {"INEnumValueName": "fast", "INEnumValueIndex": 1}, {"INEnumValueName": "slow", "INEnumValueIndex": 5}, {"INEnumValueName": "default"}]}]}
def I(name, params, **kw):
    d = {"INIntentName": name, "INIntentType": "Custom", "INIntentParameters": params,
         "INIntentResponse": {"INIntentResponseCodes": [{"INIntentResponseCodeName": "success", "INIntentResponseCodeSuccess": True}, {"INIntentResponseCodeName": "failure"}]}}
    d.update({f"INIntent{k}": v for k, v in kw.items()})
    return d
TY = [("S", "String", {}), ("I", "Integer", {}), ("O", "Object", {"ObjectType": "Thing"}), ("B", "Object", {}), ("E", "Integer", {"EnumType": "Mode"}),
      ("P", "Person", {}), ("C", "CurrencyAmount", {}), ("L", "Placemark", {}), ("D", "Date", {}), ("U", "URL", {}), ("F", "File", {}), ("Pay", "PaymentMethod", {}), ("Dist", "Distance", {})]
def params(flags):
    ps = []
    for n, t, ex in TY:
        for m in (False, True):
            kw = dict(ex); kw.update(flags)
            if m: kw["SupportsMultipleValues"] = True
            ps.append(P(f"p{n}{'Multi' if m else ''}", t, **kw))
    return ps
V = {
 "dynres": (dict(SupportsDynamicEnumeration=True, SupportsResolution=True), {}),
 "dynconf": (dict(SupportsDynamicEnumeration=True, Configurable=True), {}),
 "dynsearch": (dict(SupportsDynamicEnumeration=True, Configurable=True, SupportsSearch=True), {}),
 "dynwidget": (dict(SupportsDynamicEnumeration=True), dict(Configurable=True, EligibleForWidgets=True)),
 "dynwidgetonly": (dict(SupportsDynamicEnumeration=True), dict(EligibleForWidgets=True)),
 "confonly": (dict(Configurable=True), {}),
 "resonly": (dict(SupportsResolution=True), {}),
}
for ver in ("1.0", "1.2"):
    for k, (pf, inf) in V.items():
        for gh in (False, True):
            plistlib.dump(defn(ver, [I("Probe", params(pf), **inf)], gh), open(f"{out}/{k}{'-gh' if gh else ''}{ver.replace('.','')}.intentdefinition", "wb"))
