"""mkprobe.py OUTDIR: intent definitions that cover every type Xcode's intentbuilderc knows, per model version"""
import plistlib, sys, os
out = sys.argv[1]
os.makedirs(out, exist_ok=True)
TYPES = ["Decimal", "Integer", "Boolean", "Double", "Int32", "Int64", "Bool", "String", "Dictionary", "Data", "File",
         "Date", "DateComponents", "TimeInterval", "Distance", "Temperature", "Mass", "Volume", "Speed", "Energy",
         "DecimalNumber", "URL", "UUID", "UserActivity", "Range", "Placemark", "Location", "Person", "SpeakableString",
         "DateComponentsRange", "Image", "ConditionalOperator", "CurrencyAmount", "PaymentMethod", "Float", "Duration"]
def kinds():
    for t in TYPES:
        yield t, {"Type": t}
    yield "Enum", {"Type": "Integer", "EnumType": "Mode"}
    yield "Object", {"Type": "Object", "ObjectType": "Thing"}
    yield "Bare", {"Type": "Object"}
    yield "SysItem", {"Type": "Object", "ObjectType": "MediaItem", "ObjectTypeNamespace": "System"}
def param(pre, name, k, multi, extra={}):
    d = {f"{pre}Name": name}
    for kk, v in k.items():
        d[f"{pre}{kk}"] = v
    if multi:
        d[f"{pre}SupportsMultipleValues"] = True
    d.update(extra)
    return d
def base(ver, intents, types=(), enums=True):
    d = {"INIntentDefinitionModelVersion": ver, "INIntentDefinitionNamespace": "PRB", "INIntentDefinitionSystemVersion": "21A559",
         "INIntentDefinitionToolsBuildVersion": "13A1030d", "INIntentDefinitionToolsVersion": "13.1", "INIntents": intents,
         "INTypes": list(types)}
    d["INEnums"] = [{"INEnumName": "Mode", "INEnumType": "Regular", "INEnumValues": [{"INEnumValueName": "unknown", "INEnumValueIndex": 0}, {"INEnumValueName": "fast", "INEnumValueIndex": 1}]}] if enums else []
    return d
def thing(props):
    return {"INTypeName": "Thing", "INTypeDisplayName": "Thing", "INTypeProperties": [
        {"INTypePropertyDefault": True, "INTypePropertyName": "identifier", "INTypePropertyType": "String"},
        {"INTypePropertyDefault": True, "INTypePropertyName": "displayString", "INTypePropertyType": "String"}] + props}
def intent(name, params, rparams=(), codes=None, **kw):
    d = {"INIntentName": name, "INIntentCategory": "generic", "INIntentType": "Custom", "INIntentParameters": params,
         "INIntentResponse": {"INIntentResponseCodes": codes or [{"INIntentResponseCodeName": "success", "INIntentResponseCodeSuccess": True}, {"INIntentResponseCodeName": "failure"}],
                              "INIntentResponseParameters": list(rparams)}}
    d.update(kw)
    return d
for ver in ["1.0", "1.1", "1.2"]:
    v = ver.replace(".", "")
    ps, rs, tps, dyn = [], [], [], []
    for n, k in kinds():
        for m in (False, True):
            nm = f"p{n}{'Multi' if m else ''}"
            ps.append(param("INIntentParameter", nm, k, m, {"INIntentParameterSupportsResolution": True}))
            dyn.append(param("INIntentParameter", nm, k, m, {"INIntentParameterSupportsDynamicEnumeration": True, **({"INIntentParameterSupportsSearch": True} if m else {})}))
            rs.append(param("INIntentResponseParameter", nm, k, m))
            tps.append(param("INTypeProperty", nm, k, m))
    plistlib.dump(base(ver, [intent("Params", ps)], [thing([])]), open(f"{out}/params{v}.intentdefinition", "wb"))
    plistlib.dump(base(ver, [intent("Dyn", dyn)], [thing([])]), open(f"{out}/dyn{v}.intentdefinition", "wb"))
    plistlib.dump(base(ver, [intent("Resp", [], rs)], [thing([])]), open(f"{out}/resp{v}.intentdefinition", "wb"))
    plistlib.dump(base(ver, [], [thing(tps)]), open(f"{out}/props{v}.intentdefinition", "wb"))
    # response codes and their format strings
    rp = [param("INIntentResponseParameter", "reason", {"Type": "String"}, False), param("INIntentResponseParameter", "count", {"Type": "Integer"}, False),
          param("INIntentResponseParameter", "mode", {"Type": "Integer", "EnumType": "Mode"}, False), param("INIntentResponseParameter", "thing", {"Type": "Object", "ObjectType": "Thing"}, False),
          param("INIntentResponseParameter", "names", {"Type": "String"}, True), param("INIntentResponseParameter", "flag", {"Type": "Boolean"}, False)]
    C = lambda n, f=None, s=False: {"INIntentResponseCodeName": n, **({"INIntentResponseCodeFormatString": f} if f else {}), **({"INIntentResponseCodeSuccess": True} if s else {})}
    codes = [C("success", "Done ${count} with ${thing}", True), C("failure", "Failed: ${reason}"), C("customOk", "Got ${names} and ${mode}", True),
             C("customFail", "Bad ${reason} ${count} ${flag}"), C("customPlain"), C("customSame", "${reason}", True), C("failureRequiringAppLaunch", "Open ${reason}"),
             C("inProgress", "Working ${count}"), C("ready", "Ready ${reason}"), C("continueInApp", "Continue ${reason}")]
    plistlib.dump(base(ver, [intent("Codes", [], rp, codes)], [thing([])]), open(f"{out}/codes{v}.intentdefinition", "wb"))
