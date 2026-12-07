#!/usr/bin/env python3
"""Writes the Core Data mapping models the mapc fixtures use (src/*.xcmappingmodel): a two-version "Garden" model of
our own, kept in the mapping model the way Xcode keeps it (xcmapping.xml, Core Data's XML store, with both models as
Xcode's archived XDPMModel), covering what mapc reads: uniqueness constraints (also compound and on a relationship),
version hash modifiers, optional / transient / external-storage flags, to-one and ordered to-many relationships with
inverses, every entity mapping type (Copy, Transform from a changed or a dropped property, Add, Remove, Custom with a
policy class, Undefined), custom value expressions and a relationship mapping without an expression.
Only models written here: no copies of other projects' models. The goldens (golden/*.cdm) are Apple's
`xcrun mapc src/X.xcmappingmodel golden/X.cdm` (Xcode 27.2) on these files.
    tests/dev/fixtures/mapc/make_mapping.py"""
import base64, os, plistlib
from plistlib import UID

HERE = os.path.dirname(os.path.abspath(__file__))

# attribute types (NSAttributeType)
I16, I32, DBL, STR, DATE, BIN = 100, 200, 500, 700, 900, 1000


def attr(t, optional=True, transient=False, external=False, default=None, vhm=None):
    return ("attr", dict(t=t, optional=optional, transient=transient, external=external, default=default, vhm=vhm))


def rel(dest, inverse=None, many=False, ordered=False, optional=True, rule=1, min=0, vhm=None):
    return ("rel", dict(dest=dest, inverse=inverse, many=many, ordered=ordered, optional=optional, rule=rule, min=min, vhm=vhm))


# entity: (properties, uniqueness constraints, version hash modifier, abstract)
V1 = {
    "Plant": ({"name": attr(STR, optional=False), "species": attr(STR), "planted": attr(DATE), "photo": attr(BIN, external=True),
               "note": attr(STR, transient=True), "spacing": attr(I32, default="0"), "bed": rel("Bed", "plants")}, [["name"]], None, False),
    "Bed": ({"label": attr(STR), "plants": rel("Plant", "bed", many=True, ordered=True, rule=2)}, [], "b1", False),
    "Tool": ({"kind": attr(I16, default="0"), "owner": attr(STR, vhm="o1")}, [["kind", "owner"]], None, False),
    "Visit": ({"when": attr(DATE, optional=False), "rating": attr(DBL), "bed": rel("Bed", min=1, optional=False)}, [], None, False),
    "Seed": ({"code": attr(STR), "packed": attr(DATE)}, [["code"]], None, False),
    "Path": ({"length": attr(DBL, default="1"), "surface": attr(STR)}, [], None, False),
    "Fence": ({"height": attr(I16), "material": attr(STR), "color": attr(STR)}, [], None, False),
}
V2 = {
    "Plant": ({"name": attr(STR, optional=False), "species": attr(STR, optional=False), "planted": attr(DATE), "photo": attr(BIN, external=True),
               "note": attr(STR, transient=True), "spacing": attr(I32, default="0"), "bed": rel("Bed", "plants"),
               "harvests": rel("Harvest", "plant", many=True, rule=2)}, [["name"], ["species", "name"]], None, False),
    "Bed": ({"label": attr(STR), "width": attr(I32, default="1"), "plants": rel("Plant", "bed", many=True, ordered=True, rule=2)}, [], "b1", False),
    "Harvest": ({"weight": attr(DBL), "plant": rel("Plant", "harvests")}, [["plant"]], None, False),
    "Visit": ({"when": attr(DATE, optional=False), "rating": attr(DBL), "bed": rel("Bed", min=1, optional=False)}, [], None, False),
    "Seed": ({"code": attr(STR), "packed": attr(DATE), "origin": attr(STR)}, [["code"]], "s2", False),
    "Path": ({"length": attr(DBL, default="2"), "surface": attr(STR)}, [], None, False),
    "Fence": ({"height": attr(I16), "material": attr(STR)}, [], None, False),
}


class Archive:
    """An NSKeyedArchiver object table (what IDEModelFoundation reads; any valid layout does)"""

    def __init__(self):
        self.objs, self.classes = ["$null"], {}

    def add(self, x):
        self.objs.append(x)
        return UID(len(self.objs) - 1)

    def cls(self, *chain):
        if chain not in self.classes:
            self.classes[chain] = self.add({"$classname": chain[0], "$classes": list(chain)})
        return self.classes[chain]

    def obj(self, chain, **fields):
        u = self.add(None)
        self.objs[u.data] = dict(fields, **{"$class": self.cls(*chain)})
        return u

    def val(self, v):
        if v is None:
            return UID(0)
        if isinstance(v, UID):
            return v
        if isinstance(v, (str, int, float)) and not isinstance(v, bool):
            return self.add(v)
        if isinstance(v, bool):
            return v
        if isinstance(v, list):
            return self.obj(("NSMutableArray", "NSArray", "NSObject"), **{"NS.objects": [self.val(x) for x in v]})
        if isinstance(v, dict):
            return self.obj(("NSMutableDictionary", "NSDictionary", "NSObject"), **{"NS.keys": [self.val(k) for k in v], "NS.objects": [self.val(x) for x in v.values()]})
        raise TypeError(v)

    def data(self, root):
        return plistlib.dumps({"$archiver": "NSKeyedArchiver", "$version": 100000, "$objects": self.objs, "$top": {"root": root}}, fmt=plistlib.FMT_BINARY)


NAMED = ("XDUMLNamedElementImp", "XDUMLElementImp", "NSObject")
CLASSIFIER = ("XDUMLClassifierImp", "XDUMLNamespaceImp") + NAMED
PROPERTY = ("XDUMLPropertyImp",) + NAMED


def xd_model(entities):
    a = Archive()
    model = a.obj(("XDPMModel", "XDModel", "NSObject"))
    package = a.obj(("XDModelPackage", "XDUMLPackageImp", "XDUMLNamespaceImp") + NAMED)
    generic = a.obj(("XDUMLClassImp",) + CLASSIFIER, _name=a.val("XDGenericRecordClass"), _uniqueElementID=UID(0), _isAbstract=False, _owner=UID(0), _visibility=0)
    yes, ordered = a.val("YES"), a.val("ordered")
    ids = iter(range(1000, 100000, 7))

    def stereotype(owner, name, values):
        st = a.obj(("XDUMLStereotypeImp", "XDUMLClassImp") + CLASSIFIER)
        props = {}
        for k, v in values.items():
            props[k] = a.obj(PROPERTY, _name=a.val(k), _default=v if isinstance(v, UID) else a.add(v) if isinstance(v, bool) else a.val(v), _owner=st, _type=UID(0), _association=UID(0),
                             _isReadOnly=False, _isStatic=False, _isUnique=False, _visibility=0, _isDerived=False, _isOrdered=False, _isComposite=False,
                             _uniqueElementID=UID(0), _isLeaf=False)
        a.objs[st.data].update(_owner=owner, _name=a.val(name), _uniqueElementID=UID(0), _visibility=0, _isAbstract=False,
                               XDBucketForOwnedAttributesordered=ordered, XDBucketForOwnedAttributeswasEncoded=yes,
                               XDBucketForOwnedAttributesstorage=a.val(dict(props)))
        return st

    ents = {n: a.obj(("XDPMEntity",) + CLASSIFIER) for n in entities}
    props = {}
    for n, (ps, _, _, _) in entities.items():
        for pn, (kind, _) in ps.items():
            chain = ("XDPMAttribute" if kind == "attr" else "XDPMRelationship", "XDPMProperty") + PROPERTY
            props[n, pn] = a.obj(chain)
    for n, (ps, unique, vhm, abstract) in entities.items():
        e = ents[n]
        owned = {}
        for pn, (kind, p) in ps.items():
            u = props[n, pn]
            sts = {"XD_PPropStereotype": stereotype(u, "XD_PPropStereotype", {
                "XD_PPSK_isStoredInTruthFile": False, "XD_PPSK_versionHashModifier": p["vhm"], "XD_PPSK_userInfo": {}, "XD_PPSK_isIndexed": False,
                "XD_PPSK_isOptional": p["optional"], "XD_PPSK_isSpotlightIndexed": False, "XD_PPSK_elementID": None,
                "XD_PPSK_isTransient": p.get("transient", False)})}
            if kind == "attr":
                sts["XD_PAtt_Stereotype"] = stereotype(u, "XD_PAtt_Stereotype", {
                    "XD_PAttK_allowsExternalBinaryDataStorage": p["external"], "XD_PAttK_attributeType": p["t"],
                    "XD_PAttK_defaultValueAsString": p["default"], "XD_PAttK_maxValueString": None, "XD_PAttK_minValueString": None,
                    "XD_PAttK_regularExpressionString": None, "XD_PAttK_valueTransformerName": None})
            else:
                sts["XD_PR_Stereotype"] = stereotype(u, "XD_PR_Stereotype", {
                    "XD_PRK_deleteRule": p["rule"], "XD_PRK_destination": ents[p["dest"]],
                    "XD_PRK_inverseRelationship": props[p["dest"], p["inverse"]] if p["inverse"] else UID(0),
                    "XD_PRK_isToMany": p["many"], "XD_PRK_maxCount": 0 if p["many"] else 1, "XD_PRK_minCount": p["min"], "XD_PRK_ordered": p["ordered"]})
            a.objs[u.data].update(_name=a.val(pn), _owner=e, _type=UID(0), _default=UID(0), _association=UID(0), _isReadOnly=False, _isStatic=False,
                                  _isUnique=False, _visibility=0, _isDerived=False, _isOrdered=False, _isComposite=False, _uniqueElementID=next(ids),
                                  _isLeaf=False, XDBucketForStereotypesordered=ordered, XDBucketForStereotypeswasEncoded=yes,
                                  XDBucketForStereotypesstorage=a.val(sts))
            owned[pn] = u
        st = stereotype(e, "XD_PStereotype", {
            "XDPMUniquenessConstraints": unique, "XDPMCompoundIndexes": [], "XD_PSK_classMapping": generic, "XD_PSK_elementID": None,
            "XD_PSK_entityClassName": n, "XD_PSK_fetchRequestsArray": [], "XD_PSK_isAbstract": abstract, "XD_PSK_userInfo": {},
            "XD_PSK_versionHashModifier": vhm})
        a.objs[e.data].update(_name=a.val(n), _owner=package, _uniqueElementID=next(ids), _visibility=0, _isAbstract=abstract,
                              XDBucketForOwnedAttributesordered=ordered, XDBucketForOwnedAttributeswasEncoded=yes, XDBucketForOwnedAttributesstorage=a.val(owned),
                              XDBucketForStereotypesordered=ordered, XDBucketForStereotypeswasEncoded=yes, XDBucketForStereotypesstorage=a.val({"XD_PStereotype": st}),
                              XDBucketForGeneralizationsordered=ordered, XDBucketForGeneralizationsduplicates=a.val("duplicates"),
                              XDBucketForGeneralizationswasEncoded=yes, XDBucketForGeneralizationsstorage=a.val([]))
    a.objs[package.data].update(_name=a.val(""), _owner=UID(0), _xd_owningModel=model, _visibility=0, _uniqueElementID=UID(0),
                                XDBucketForClassesstorage=a.val(dict(ents)), **{f"XDBucketFor{b}{s}": (yes if s == "wasEncoded" else a.val({}))
                                                                              for b in ("Packages", "Interfaces", "DataTypes") for s in ("storage", "wasEncoded")},
                                XDBucketForClasseswasEncoded=yes)
    a.objs[model.data].update(_xd_rootPackage=package, _xd_modelName=UID(0), _xd_comments=a.val([]), _configurationsByName=a.val({}),
                              _modelVersionIdentifier=a.val(""))
    return a.data(model)


def expression(function, args):
    """An archived NSExpression: FUNCTION($variable, selector, args...) where an arg is "$source.path" or a string"""
    a = Archive()
    var = lambda name: a.obj(("NSVariableExpression", "NSExpression", "NSObject"), NSVariable=a.val(name), NSExpressionType=2)

    def arg(s):
        if s.startswith("$source."):
            spec = a.obj(("NSKeyPathSpecifierExpression", "NSExpression", "NSObject"), NSExpressionType=10, NSKeyPath=a.val(s[8:]))
            return a.obj(("NSKeyPathExpression", "NSFunctionExpression", "NSExpression", "NSObject"), NSOperand=var("source"),
                         NSSelectorName=a.val("valueForKeyPath:"), NSExpressionType=4,
                         NSArguments=a.obj(("NSMutableArray", "NSArray", "NSObject"), **{"NS.objects": [spec]}))
        return a.obj(("NSConstantValueExpression", "NSExpression", "NSObject"), NSConstantValue=a.val(s), NSExpressionType=0)
    variable, selector = function
    root = a.obj(("NSFunctionExpression", "NSExpression", "NSObject"), NSOperand=var(variable), NSSelectorName=a.val(selector), NSExpressionType=4,
                 NSArguments=a.obj(("NSArray", "NSObject"), **{"NS.objects": [arg(x) for x in args]}))
    return a.data(root)


HEADER = """<?xml version="1.0" standalone="yes"?>
<!DOCTYPE database SYSTEM "file:///System/Library/DTDs/CoreData.dtd">

<database>
    <databaseInfo>
        <version>134481920</version>
        <UUID>{uuid}</UUID>
        <nextObjectID>{next}</nextObjectID>
        <metadata>
            <plist version="1.0">
                <dict>
                    <key>NSPersistenceFrameworkVersion</key>
                    <integer>754</integer>
                    <key>NSStoreModelVersionHashes</key>
                    <dict>
                        <key>XDDevAttributeMapping</key>
                        <data>
		0plcXXRN7XHKl5CcF+fwriFmUpON3ZtcI/AfK748aWc=
		</data>
                        <key>XDDevEntityMapping</key>
                        <data>
		qeN1Ym3TkWN1G6dU9RfX6Kd2ccEvcDVWHpd3LpLgboI=
		</data>
                        <key>XDDevMappingModel</key>
                        <data>
		EqtMzvRnVZWkXwBHu4VeVGy8UyoOe+bi67KC79kphlQ=
		</data>
                        <key>XDDevPropertyMapping</key>
                        <data>
		XN33V44TTGY4JETlMoOB5yyTKxB+u4slvDIinv0rtGA=
		</data>
                        <key>XDDevRelationshipMapping</key>
                        <data>
		akYY9LhehVA/mCb4ATLWuI9XGLcjpm14wWL1oEBtIcs=
		</data>
                    </dict>
                    <key>NSStoreModelVersionHashesVersion</key>
                    <integer>3</integer>
                    <key>NSStoreModelVersionIdentifiers</key>
                    <array>
                        <string></string>
                    </array>
                </dict>
            </plist>
        </metadata>
    </databaseInfo>
"""


def esc(s):
    return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace('"', "&quot;")


def b64(b):
    s = base64.b64encode(b).decode()
    return "\n".join(s[i:i + 76] for i in range(0, len(s), 76)) + "\n"


def mapping_xml(uuid, src_path, dst_path, src, dst, mappings):
    """mappings: (number, fields, [(attribute, expression data or None)], [(relationship, autogenerate)])"""
    objs, n = [], [100]

    def new(kind):
        n[0] += 1
        objs.append([f"z{n[0]}", kind, [], []])
        return objs[-1]
    model = new("XDDEVMAPPINGMODEL")
    ems = []
    for number, fields, attrs, rels in mappings:
        em = new("XDDEVENTITYMAPPING")
        ems.append(em[0])
        for k, v in fields.items():
            em[2].append(f'<attribute name="{k}" type="string">{esc(v)}</attribute>')
        em[2] += [f'<attribute name="mappingtypename" type="string">Undefined</attribute>', f'<attribute name="mappingnumber" type="int16">{number}</attribute>',
                  '<attribute name="autogenerateexpression" type="bool">1</attribute>']
        em[3].append(f'<relationship name="mappingmodel" type="1/1" destination="XDDEVMAPPINGMODEL" idrefs="{model[0]}"></relationship>')
        ids = {"XDDEVATTRIBUTEMAPPING": [], "XDDEVRELATIONSHIPMAPPING": []}
        for kind, items in (("XDDEVATTRIBUTEMAPPING", attrs), ("XDDEVRELATIONSHIPMAPPING", rels)):
            for name, extra in items:
                pm = new(kind)
                ids[kind].append(pm[0])
                if kind == "XDDEVATTRIBUTEMAPPING" and extra:
                    pm[2].append(f'<attribute name="valueexpressiondata" type="binary">{b64(extra)}</attribute>')
                if kind == "XDDEVRELATIONSHIPMAPPING":
                    pm[2].append(f'<attribute name="autogenerateexpression" type="bool">{1 if extra else 0}</attribute>')
                pm[2].append(f'<attribute name="name" type="string">{esc(name)}</attribute>')
                pm[3].append(f'<relationship name="entitymapping" type="1/1" destination="XDDEVENTITYMAPPING" idrefs="{em[0]}"></relationship>')
        em[3].append(f'<relationship name="attributemappings" type="0/0" destination="XDDEVATTRIBUTEMAPPING" idrefs="{" ".join(ids["XDDEVATTRIBUTEMAPPING"])}"></relationship>')
        em[3].append(f'<relationship name="relationshipmappings" type="0/0" destination="XDDEVRELATIONSHIPMAPPING" idrefs="{" ".join(ids["XDDEVRELATIONSHIPMAPPING"])}"></relationship>')
    model[2] += [f'<attribute name="sourcemodelpath" type="string">{esc(src_path)}</attribute>',
                 f'<attribute name="sourcemodeldata" type="binary">{b64(xd_model(src))}</attribute>',
                 f'<attribute name="destinationmodelpath" type="string">{esc(dst_path)}</attribute>',
                 f'<attribute name="destinationmodeldata" type="binary">{b64(xd_model(dst))}</attribute>']
    model[3].append(f'<relationship name="entitymappings" type="0/0" destination="XDDEVENTITYMAPPING" idrefs="{" ".join(ems)}"></relationship>')
    out = HEADER.format(uuid=uuid, next=n[0] + 1)
    # the model object last, as Xcode writes it
    for oid, kind, a, r in objs[1:] + objs[:1]:
        out += f'    <object type="{kind}" id="{oid}">\n' + "".join(f"        {x}\n" for x in a + r) + "    </object>\n"
    return out + "</database>"


def props(ver, entity, kind):
    return [p for p, (k, _) in ver[entity][0].items() if k == kind]


def garden():
    m = []
    # mapping numbers out of file order: mapc sorts by them
    m.append((3, {"sourcename": "Plant", "destinationname": "Plant"}, [(p, None) for p in props(V2, "Plant", "attr")],
              [(p, True) for p in props(V2, "Plant", "rel")]))
    m.append((1, {"sourcename": "Bed", "destinationname": "Bed"}, [(p, None) for p in props(V2, "Bed", "attr")], [("plants", True)]))
    m.append((2, {"destinationname": "Harvest"}, [(p, None) for p in props(V2, "Harvest", "attr")], [("plant", True)]))
    m.append((4, {"sourcename": "Tool"}, [], []))
    m.append((5, {"sourcename": "Visit", "destinationname": "Visit"},
              [("when", None), ("rating", expression(("source", "valueForKeyPath:"), ["rating"]))], [("bed", False)]))
    m.append((6, {"sourcename": "Seed", "destinationname": "Seed", "migrationpolicyclassname": "SeedPolicy"},
              [("code", None), ("packed", None), ("origin", expression(("entityPolicy", "originForCode:"), ["$source.code"]))], []))
    m.append((7, {"name": "Leftover"}, [], []))
    m.append((8, {"sourcename": "Path", "destinationname": "Path"}, [("length", None), ("surface", None)], []))
    m.append((9, {"sourcename": "Fence", "destinationname": "Fence"}, [("height", None), ("material", None)], []))
    return mapping_xml("6B0C2F1E-3D4A-4C5B-9E8F-0A1B2C3D4E5F", "Garden/Garden.xcdatamodeld/Garden.xcdatamodel",
                       "Garden/Garden.xcdatamodeld/Garden 2.xcdatamodel", V1, V2, m)


if __name__ == "__main__":
    d = os.path.join(HERE, "src", "Garden.xcmappingmodel")
    os.makedirs(d, exist_ok=True)
    with open(os.path.join(d, "xcmapping.xml"), "w") as f:
        f.write(garden())
