#!/usr/bin/env python3
"""Writes the synthetic Core ML models the coremlc fixtures use (models/): every feature type the generated classes
handle, a classifier with integer labels, a tiny neural network (also as an .mlpackage) and an iOS 16 model, models for every naming case, and the corpus models slimmed.
Needs Python modules made by protoc from coremltools' mlmodel/format/*.proto:
    protoc --python_out=PB *.proto;  PB=PB [CORPUS=a.mlmodel:b.mlmodel] tests/dev/fixtures/coremlc/make_models.py"""
import json, os, shutil, sys
sys.path.insert(0, os.environ["PB"])
import Model_pb2 as M
import FeatureTypes_pb2 as F

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "models")
A = F.ArrayFeatureType


def feat(lst, name, desc="", optional=False):
    f = lst.add()
    f.name = name
    if desc:
        f.shortDescription = desc
    f.type.isOptional = optional
    return f.type


def image(t, w, h, cs):
    t.imageType.width, t.imageType.height, t.imageType.colorSpace = w, h, cs
    return t.imageType


def array(t, shape, dt):
    t.multiArrayType.shape.extend(shape)
    t.multiArrayType.dataType = dt
    return t.multiArrayType


def meta(m, desc, author="", lic="", ver="", user=None):
    md = m.description.metadata
    md.shortDescription, md.author, md.license, md.versionString = desc, author, lic, ver
    for k, v in (user or {}).items():
        md.userDefined[k] = v


def features():
    m = M.Model()
    m.specificationVersion = 4
    d = m.description
    meta(m, "Every feature type", "x86Sim", "MIT", "1.2", {"origin": "synthetic"})
    feat(d.input, "count", "A count").int64Type.SetInParent()
    feat(d.input, "scale", "A scale").doubleType.SetInParent()
    feat(d.input, "text").stringType.SetInParent()
    g = image(feat(d.input, "gray", "A gray image"), 64, 32, F.ImageFeatureType.GRAYSCALE)
    for w, h in ((64, 32), (128, 64)):
        s = g.enumeratedSizes.sizes.add()
        s.width, s.height = w, h
    p = image(feat(d.input, "photo", "A photo"), 100, 100, F.ImageFeatureType.BGR)
    p.imageSizeRange.widthRange.lowerBound, p.imageSizeRange.widthRange.upperBound = 50, 200
    p.imageSizeRange.heightRange.lowerBound, p.imageSizeRange.heightRange.upperBound = 50, -1
    array(feat(d.input, "tensor", "A tensor"), [1, 3, 8], A.FLOAT32)
    fl = array(feat(d.input, "flex"), [2, 4], A.DOUBLE)
    for lo, hi in ((1, 4), (4, -1)):
        r = fl.shapeRange.sizeRanges.add()
        r.lowerBound, r.upperBound = lo, hi
    it = array(feat(d.input, "ints", "Integers"), [5], A.INT32)
    for s in ([5], [10]):
        it.enumeratedShapes.shapes.add().shape.extend(s)
    feat(d.input, "map", "A map").dictionaryType.int64KeyType.SetInParent()
    sq = feat(d.input, "words", "Words").sequenceType
    sq.stringType.SetInParent()
    sq.sizeRange.lowerBound, sq.sizeRange.upperBound = 1, 8
    feat(d.input, "my-input 2", "Odd name").doubleType.SetInParent()
    array(feat(d.output, "out_array", "An array"), [10], A.DOUBLE)
    image(feat(d.output, "out_image", "An image"), 32, 32, F.ImageFeatureType.RGB)
    feat(d.output, "out_dict", "A dictionary").dictionaryType.stringKeyType.SetInParent()
    feat(d.output, "out_int").int64Type.SetInParent()
    feat(d.output, "out_double", "A double").doubleType.SetInParent()
    feat(d.output, "out_string", "A string").stringType.SetInParent()
    sq = feat(d.output, "out_seq", "A sequence").sequenceType
    sq.int64Type.SetInParent()
    m.customModel.className = "FeaturesModel"
    m.customModel.description = "synthetic"
    return m


def labels():
    m = M.Model()
    m.specificationVersion = 1
    d = m.description
    meta(m, "Integer labels")
    array(feat(d.input, "x", "Input"), [3], A.DOUBLE)
    feat(d.output, "label", "Most likely").int64Type.SetInParent()
    feat(d.output, "probs", "Probabilities").dictionaryType.int64KeyType.SetInParent()
    d.predictedFeatureName, d.predictedProbabilitiesName = "label", "probs"
    g = m.glmClassifier
    g.weights.add().value.extend([0.5, -0.25, 1.0])
    g.offset.extend([0.1])
    g.postEvaluationTransform = g.Logit
    g.classEncoding = g.ReferenceClass
    g.int64ClassLabels.vector.extend([7, 3])
    return m


def tiny():
    m = M.Model()
    m.specificationVersion = 4
    d = m.description
    meta(m, "A tiny network", "x86Sim")
    array(feat(d.input, "x", "Input vector"), [4], A.FLOAT32)
    array(feat(d.output, "y", "Output vector"), [2], A.FLOAT32)
    nn = m.neuralNetwork
    L = nn.layers.add()
    L.name, L.input[:], L.output[:] = "fc", ["x"], ["y"]
    ip = L.innerProduct
    ip.inputChannels, ip.outputChannels, ip.hasBias = 4, 2, True
    ip.weights.floatValue.extend([0.5, 1.0, -1.0, 2.0, 0.25, 0.0, 1.5, -0.5])
    ip.bias.floatValue.extend([0.1, 0.2])
    return m


def half():
    m = M.Model()
    m.specificationVersion = 7
    d = m.description
    meta(m, "Float16 and an optional input")
    array(feat(d.input, "h", "Half input"), [2, 2], A.FLOAT16)
    o = array(feat(d.input, "opt", "Optional with default", optional=True), [3], A.FLOAT32)
    o.floatDefaultValue = 0.5
    array(feat(d.output, "h_out", "Half output"), [2, 2], A.FLOAT16)
    array(feat(d.output, "opt_out"), [3], A.FLOAT32)
    m.neuralNetwork.arrayInputShapeMapping = 1  # EXACT_ARRAY_MAPPING
    for i, o in (("h", "h_out"), ("opt", "opt_out")):
        L = m.neuralNetwork.layers.add()
        L.name, L.input[:], L.output[:] = o, [i], [o]
        L.activation.linear.alpha = 1.0
    return m


def small(spec):
    m = M.Model()
    m.specificationVersion = spec
    d = m.description
    meta(m, f"Specification version {spec}")
    feat(d.input, "x", "An input").doubleType.SetInParent()
    feat(d.output, "y", "An output").doubleType.SetInParent()
    m.customModel.className = "SmallModel"
    return m


def names():
    m = M.Model()
    m.specificationVersion = 7
    d = m.description  # no metadata at all
    for n in ("class", "default", "self", "Type", "1st", "a.b", "inputValue"):
        feat(d.input, n).doubleType.SetInParent()
    image(feat(d.input, "depth", "Depth"), 16, 8, F.ImageFeatureType.GRAYSCALE_FLOAT16)
    array(feat(d.input, "four"), [1, 2, 3, 4], A.INT32)
    sq = feat(d.output, "tokens", "Tokens").sequenceType
    sq.stringType.SetInParent()
    image(feat(d.output, "mask", "A mask"), 16, 8, F.ImageFeatureType.GRAYSCALE)
    feat(d.output, "featureNames", "Clash").int64Type.SetInParent()
    m.customModel.className = "NamesModel"
    return m


def write(name, m):
    with open(os.path.join(OUT, name), "wb") as f:
        f.write(m.SerializeToString())


def package(name, m):
    p = os.path.join(OUT, name)
    shutil.rmtree(p, ignore_errors=True)
    os.makedirs(os.path.join(p, "Data/com.apple.CoreML"))
    with open(os.path.join(p, "Data/com.apple.CoreML/model.mlmodel"), "wb") as f:
        f.write(m.SerializeToString())
    ident = "6C2F5B2E-9A41-4F5B-8E57-1D2C3B4A5F60"
    man = {"fileFormatVersion": "1.0.0", "itemInfoEntries": {ident: {"author": "com.apple.CoreML", "description": "CoreML Model Specification", "name": "model.mlmodel", "path": "com.apple.CoreML/model.mlmodel"}}, "rootModelIdentifier": ident}
    with open(os.path.join(p, "Manifest.json"), "w") as f:
        json.dump(man, f, indent=2)


def slim(src, dst):
    """A corpus model without its weights' values (one value each, same storage type): what generate, metadata.json
    and the layer histogram read is all there"""
    import NeuralNetwork_pb2 as NN
    m = M.Model()
    with open(src, "rb") as f:
        m.ParseFromString(f.read())

    def walk(msg):
        if isinstance(msg, NN.WeightParams):
            del msg.floatValue[1:]
            for k in ("float16Value", "rawValue", "int8RawValue"):
                if getattr(msg, k):
                    setattr(msg, k, getattr(msg, k)[:2])
            if msg.HasField("quantization"):
                q = msg.quantization
                if q.HasField("lookupTableQuantization"):
                    del q.lookupTableQuantization.floatValue[1:]
                if q.HasField("linearQuantization"):
                    del q.linearQuantization.scale[1:]
                    del q.linearQuantization.bias[1:]
            return
        for fd, v in msg.ListFields():
            if fd.message_type is None:
                continue
            for x in (v if getattr(fd, "is_repeated", False) else [v]):
                if hasattr(x, "ListFields"):
                    walk(x)
    walk(m)
    write(dst, m)


os.makedirs(OUT, exist_ok=True)
write("Features.mlmodel", features())
write("Labels.mlmodel", labels())
write("Tiny.mlmodel", tiny())
write("Half.mlmodel", half())
package("TinyPackage.mlpackage", tiny())
write("Spec5.mlmodel", small(5))
write("Spec6.mlmodel", small(6))
write("2nd model-v1.mlmodel", names())
# DeTeXt's and ARKit-Sampler's models (CORPUS: their checkouts' .mlmodel files), slimmed
for src in os.environ.get("CORPUS", "").split(":"):
    if src:
        slim(src, os.path.basename(src))
