/*
 * Copyright (c) 2026, Samuel Zormeister
 *
 * Redistribution and use in source and binary forms, with or without
 * modification, are permitted provided that the following conditions are met:
 *
 * 1. Redistributions of source code must retain the above copyright notice, this
 *    list of conditions and the following disclaimer.
 *
 * 2. Redistributions in binary form must reproduce the above copyright notice,
 *    this list of conditions and the following disclaimer in the documentation
 *    and/or other materials provided with the distribution.
 *
 * 3. Neither the name of the copyright holder nor the names of its
 *    contributors may be used to endorse or promote products derived from
 *    this software without specific prior written permission.
 *
 * THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
 * AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
 * IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
 * DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE LIABLE
 * FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL
 * DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR
 * SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER
 * CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY,
 * OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
 * OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
 */

#import <Foundation/Foundation.h>

/// baby's first objc cli tool

NSString *targetPath;
NSString *outputPath;

bool gVerboseLog = false;

void ParseArgs(int argc, const char *argv[]) {
    for (int i = 0; i < argc; i++) {
        NSString *str = [NSString stringWithCString:(char *)argv[i] encoding:NSASCIIStringEncoding];
        if ([str isEqualToString:@"--targets"] || [str isEqualToString:@"-t"]) {
            if (argc > (i + 1)) {
                targetPath = [NSString stringWithCString:(char *)argv[i+1] encoding:NSASCIIStringEncoding];
            }
        } else if ([str isEqualToString:@"--output"]  || [str isEqualToString:@"-o"]) {
            if (argc > (i + 1)) {
                outputPath = [NSString stringWithCString:(char *)argv[i+1] encoding:NSASCIIStringEncoding];
            }
        } else if ([str isEqualToString:@"-v"]) {
            gVerboseLog = true;
        }
    }
}

void PrintUsage(void) {
    printf("Usage: targetcompiler\n");
    printf("Options:\n");
    printf("  --targets (-t) | Path to the Targets directory.\n");
    printf("  --output  (-o) | Path to the output JSON file.\n");
    printf("  -v             | Print out all processed files.\n");
}

int main(int argc, const char **argv)
{
    ParseArgs(argc, argv);
    
    if (targetPath == nil || outputPath == nil) {
        PrintUsage();
        return -1;
    }
    
    NSFileManager *mgr = [NSFileManager defaultManager];
    // NSDirectoryEnumerator reports back NSString objects relative to targetPath
    NSDirectoryEnumerator<NSString *> *enumerator = [mgr enumeratorAtPath:targetPath];
    NSString *obj;
    
    NSMutableArray *outputArray = [NSMutableArray array];
    
    while ((obj = [enumerator nextObject])) {
        NSString *real = [NSString stringWithFormat:@"%@/%@", targetPath, obj];
        
        if ([mgr isReadableFileAtPath:real]) {
            NSInputStream *stream = [NSInputStream inputStreamWithFileAtPath:real];
            [stream open];
            id obj = [NSJSONSerialization JSONObjectWithStream:stream options:NSJSONReadingMutableContainers error:NULL];
            if ([obj isKindOfClass:[NSArray class]]) {
                NSArray *array = (NSArray *)obj;
                [array enumerateObjectsUsingBlock:^(id  _Nonnull object, NSUInteger idx, BOOL * _Nonnull stop) {
                    [outputArray addObject:object];
                }];
            }
            [stream close];
        }
    }
    
    NSOutputStream *output = [NSOutputStream outputStreamToFileAtPath:outputPath append:FALSE];
    [output open];
    
    [NSJSONSerialization writeJSONObject:outputArray toStream:output options:0 error:NULL];
    [output close];
}
