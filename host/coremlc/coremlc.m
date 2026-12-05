// x86Sim: the compiler half of `x86sim tool coremlc` (core dev/coremlc). Xcode's coremlc statically links Core ML's
// model compiler; the simulator runtime's CoreML.framework carries the same compiler (CoreML 3600.25.2 in iOS 27.2,
// 3600.25.1 in Xcode 27.2's coremlc), so this arm64 program runs it under libarm64jit (tests/arm64/run.sh, no booted
// device) and the .mlmodelc it writes is Core ML's own. It prints what coremlc reports, one line each:
//   file <path>      a file the compiler wrote (MLCompilerResult.outputFiles: the list coremlc prints)
//   warning <text>   a warning the compiler gave (MLCompilerOptions.warnings)
//   error <text>     why it failed (the NSError), exit 1
// Usage: coremlc <model.mlmodel|.mlpackage> <output dir> <platform|-> <deployment target|-> <container|->
#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import <CoreML/CoreML.h>

@interface MLCompilerOptions : NSObject
+ (id)defaultOptions;
@property (retain) NSMutableArray *warnings;
@property (retain) NSString *platform;
@property (retain) NSString *platformVersion;
@property BOOL containerIsCloud;
@end
@interface MLCompilerResult : NSObject
@property (retain) NSArray *outputFiles;
@end
@interface MLCompiler : NSObject
+ (MLCompilerResult *)compileModelAtURL:(NSURL *)url toURL:(NSURL *)to options:(MLCompilerOptions *)options error:(NSError **)error;
@end

static void line(const char *kind, NSString *s) {
    // one line per item: newlines inside a message would split it
    s = [[s componentsSeparatedByCharactersInSet:NSCharacterSet.newlineCharacterSet] componentsJoinedByString:@" "];
    printf("%s %s\n", kind, s.UTF8String);
}

int main(int argc, char **argv) {
    @autoreleasepool {
        if (argc != 6) {
            fprintf(stderr, "usage: coremlc <model> <output dir> <platform|-> <deployment target|-> <container|->\n");
            return 2;
        }
        Class compiler = objc_getClass("MLCompiler"), opts = objc_getClass("MLCompilerOptions");
        if (!compiler || !opts) {
            line("error", @"this runtime's CoreML has no MLCompiler");
            return 1;
        }
        MLCompilerOptions *o = [opts defaultOptions];
        o.warnings = [NSMutableArray array];
        if (strcmp(argv[3], "-")) o.platform = @(argv[3]);
        if (strcmp(argv[4], "-")) o.platformVersion = @(argv[4]);
        o.containerIsCloud = !strcmp(argv[5], "cloud");
        NSError *e = nil;
        MLCompilerResult *r = [compiler compileModelAtURL:[NSURL fileURLWithPath:@(argv[1])] toURL:[NSURL fileURLWithPath:@(argv[2]) isDirectory:YES] options:o error:&e];
        for (id w in o.warnings) line("warning", [w description]);
        if (!r) {
            line("error", e.localizedDescription ?: @"compile failed");
            return 1;
        }
        for (id f in r.outputFiles) line("file", [f isKindOfClass:NSURL.class] ? [f path] : [f description]);
    }
    return 0;
}
