/*
 * Copyright (c) 2025 Huawei Device Co., Ltd.
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *     http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

// The Cangjie API is in Beta. For details on its capabilities and limitations, please refer to the README file.

package ohos.hilog

import ohos.labels.APILevel
import ohos.business_exception.BusinessException

foreign func FfiOHOSHiLogIsLoggable(domain: UInt32, tag: CString, level: UInt32): Bool

foreign func HiLogPrint(ty: UInt32, level: UInt32, domain: UInt32, tag: CString, format: CString, content: CString): Unit

foreign func FfiOHOSIsPrivateSwitchOn(): Bool

/**
 * Log level define
 */
@!APILevel[
    since: "22",
    syscap: "SystemCapability.HiviewDFX.HiLog"
]
public enum LogLevel {
    /**
     * DEBUG Log level define
     */
    @!APILevel[
        since: "22",
        syscap: "SystemCapability.HiviewDFX.HiLog"
    ]
    Debug
    |
    /**
     * INFO Log level define
     */
    @!APILevel[
        since: "22",
        syscap: "SystemCapability.HiviewDFX.HiLog"
    ]
    Info
    |
    /**
     * WARN Log level define
     */
    @!APILevel[
        since: "22",
        syscap: "SystemCapability.HiviewDFX.HiLog"
    ]
    Warning
    |
    /**
     * ERROR Log level define
     */
    @!APILevel[
        since: "22",
        syscap: "SystemCapability.HiviewDFX.HiLog"
    ]
    Error
    |
    /**
     * FATAL Log level define
     */
    @!APILevel[
        since: "22",
        syscap: "SystemCapability.HiviewDFX.HiLog"
    ]
    Fatal
    | ...

    func getValue(): UInt32 {
        match (this) {
            case Debug => 3
            case Info => 4
            case Warning => 5
            case Error => 6
            case Fatal => 7
            case _ => throw BusinessException(11105001, "Parameter error.")
        }
    }
}

let DEFAULT_LOG_TYPE: UInt32 = 0
let DOMAIN_APP_MIN: UInt32 = 0x0
let DOMAIN_APP_MAX: UInt32 = 0xffff

/**
 * Provides interfaces to generate system logs.
 */
@!APILevel[
    since: "22",
    syscap: "SystemCapability.HiviewDFX.HiLog"
]
public class Hilog {
    static let STANDARD_FORMAT = unsafe { LibC.mallocCString("%{public}s") }
    static init() {
        Thread.handleUncaughtExceptionBy {
            _: Thread, exception: Exception =>
            Hilog.error(0, "exception", "An exception has occurred:")
            Hilog.error(0, "exception", exception.toString())
            var traceElementArray = exception.getStackTrace()
            for (element in traceElementArray) {
                Hilog.error(0, "exception",
                    "\t at ${element.declaringClass}.${element.methodName}(${element.fileName}:${element.lineNumber})")
            }
        }
    }

    /**
     * Checks whether logs of the specified tag, and level can be printed.
     * @param { UInt32 } domain - Indicates the service domain, which is a hexadecimal integer ranging from 0x0 to 0xFFFF
     *                          if the value exceeds the range, logs cannot be printed.
     * @param { String } tag - Identifies the log tag, length cannot exceed 32 bytes, the excess part will be truncated.
     * @param { LogLevel } level - log level
     * @returns { Bool } Returns true if the log can be printed; false otherwise.
     */
    @!APILevel[
        since: "22",
        syscap: "SystemCapability.HiviewDFX.HiLog"
    ]
    public static func isLoggable(domain: UInt32, tag: String, level: LogLevel): Bool {
        if ((domain < DOMAIN_APP_MIN) || (domain > DOMAIN_APP_MAX)) {
            return false
        }
        unsafe {
            let cstr = LibC.mallocCString(tag)
            let result = FfiOHOSHiLogIsLoggable(domain, cstr, level.getValue())
            LibC.free(cstr)
            return result
        }
    }

    /**
     * Outputs debug-level logs.
     * @param { UInt32 } domain - Indicates the service domain, which is a hexadecimal integer ranging from 0x0 to 0xFFFF
     *                         if the value exceeds the range, logs cannot be printed.
     * @param { String } tag - Identifies the log tag, length cannot exceed 32 bytes, the excess part will be truncated.
     * @param { String } format - Indicates the log format string.
     * @param { Array<String> } args - Indicates the log parameters.
     */
    @!APILevel[
        since: "22",
        syscap: "SystemCapability.HiviewDFX.HiLog"
    ]
    public static func debug(domain: UInt32, tag: String, format: String, args: Array<String>): Unit {
        let logContent = parseLogContent(format, args)
        unsafe {
            try (
                cTag = LibC.mallocCString(tag).asResource(),
                cFormat = LibC.mallocCString(logContent).asResource()
            ) {
                HiLogPrint(DEFAULT_LOG_TYPE, LogLevel.Debug.getValue(), domain, cTag.value, STANDARD_FORMAT,
                    cFormat.value)
            }
        }
    }

    /**
     * Outputs info-level logs.
     * @param { UInt32 } domain - Indicates the service domain, which is a hexadecimal integer ranging from 0x0 to 0xFFFF
     *                          if the value exceeds the range, logs cannot be printed.
     * @param { String } tag - Identifies the log tag, length cannot exceed 32 bytes, the excess part will be truncated.
     * @param { String } format - Indicates the log format string.
     * @param { Array<String> } args - Indicates the log format parameters.
     */
    @!APILevel[
        since: "22",
        syscap: "SystemCapability.HiviewDFX.HiLog"
    ]
    public static func info(domain: UInt32, tag: String, format: String, args: Array<String>): Unit {
        let logContent = parseLogContent(format, args)
        unsafe {
            try (
                cTag = LibC.mallocCString(tag).asResource(),
                cFormat = LibC.mallocCString(logContent).asResource()
            ) {
                HiLogPrint(
                    DEFAULT_LOG_TYPE,
                    LogLevel.Info.getValue(),
                    domain,
                    cTag.value,
                    STANDARD_FORMAT,
                    cFormat.value
                )
            }
        }
    }

    /**
     * Outputs warning-level logs.
     * @param { UInt32 } domain - Indicates the service domain, which is a hexadecimal integer ranging from 0x0 to 0xFFFF
     *                          if the value exceeds the range, logs cannot be printed.
     * @param { String } tag - Identifies the log tag, length cannot exceed 32 bytes, the excess part will be truncated.
     * @param { String } format - Indicates the log format string.
     * @param { Array<String> } args - Indicates the log parameters.
     */
    @!APILevel[
        since: "22",
        syscap: "SystemCapability.HiviewDFX.HiLog"
    ]
    public static func warn(domain: UInt32, tag: String, format: String, args: Array<String>): Unit {
        let logContent = parseLogContent(format, args)
        unsafe {
            try (
                cTag = LibC.mallocCString(tag).asResource(),
                cFormat = LibC.mallocCString(logContent).asResource()
            ) {
                HiLogPrint(
                    DEFAULT_LOG_TYPE,
                    LogLevel.Warning.getValue(),
                    domain,
                    cTag.value,
                    STANDARD_FORMAT,
                    cFormat.value
                )
            }
        }
    }

    /**
     * Outputs error-level logs.
     * @param { UInt32 } domain - Indicates the service domain, which is a hexadecimal integer ranging from 0x0 to 0xFFFF
     *                          if the value exceeds the range, logs cannot be printed.
     * @param { String } tag - Identifies the log tag, length cannot exceed 32 bytes, the excess part will be truncated.
     * @param { String } format - Indicates the log format string.
     * @param { Array<String> } args - Indicates the log format parameters.
     */
    @!APILevel[
        since: "22",
        syscap: "SystemCapability.HiviewDFX.HiLog"
    ]
    public static func error(domain: UInt32, tag: String, format: String, args: Array<String>): Unit {
        let logContent = parseLogContent(format, args)
        unsafe {
            try (
                cTag = LibC.mallocCString(tag).asResource(),
                cFormat = LibC.mallocCString(logContent).asResource()
            ) {
                HiLogPrint(DEFAULT_LOG_TYPE, LogLevel.Error.getValue(), domain, cTag.value, STANDARD_FORMAT,
                    cFormat.value)
            }
        }
    }

    /**
     * Outputs fatal-level logs.
     * @param { UInt32 } domain - Indicates the service domain, which is a hexadecimal integer ranging from 0x0 to 0xFFFF
     *                          if the value exceeds the range, logs cannot be printed.
     * @param { String } tag - Identifies the log tag, length cannot exceed 32 bytes, the excess part will be truncated.
     * @param { String } format - Indicates the log format string.
     * @param { Array<String> } args - Indicates the log parameters.
     */
    @!APILevel[
        since: "22",
        syscap: "SystemCapability.HiviewDFX.HiLog"
    ]
    public static func fatal(domain: UInt32, tag: String, format: String, args: Array<String>): Unit {
        let logContent = parseLogContent(format, args)
        unsafe {
            try (
                cTag = LibC.mallocCString(tag).asResource(),
                cFormat = LibC.mallocCString(logContent).asResource()
            ) {
                HiLogPrint(DEFAULT_LOG_TYPE, LogLevel.Fatal.getValue(), domain, cTag.value, STANDARD_FORMAT,
                    cFormat.value)
            }
        }
    }

    init() {}
}

struct FormatPlaceholder {
    var endPos: Int64
    var showPriv: Bool
    var consumesArg: Bool

    init(endPos: Int64, showPriv: Bool, consumesArg: Bool) {
        this.endPos = endPos
        this.showPriv = showPriv
        this.consumesArg = consumesArg
    }
}

func isFormatFlag(c: UInt8): Bool {
    return c == b'-' || c == b'+' || c == b' ' || c == b'#' || c == b'0'
}

func isDecimalDigit(c: UInt8): Bool {
    return c >= b'0' && c <= b'9'
}

func isLengthModifier(c: UInt8): Bool {
    return c == b'h' || c == b'l' || c == b'j' || c == b'z' || c == b't' || c == b'L'
}

func isIntegerSpecifier(c: UInt8): Bool {
    return c == b'd' || c == b'i' || c == b'o' || c == b'u' || c == b'x' || c == b'X'
}

func isFloatSpecifier(c: UInt8): Bool {
    return c == b'f' || c == b'F' || c == b'e' || c == b'E' ||
        c == b'g' || c == b'G' || c == b'a' || c == b'A'
}

func isFormatSpecifier(c: UInt8): Bool {
    return isIntegerSpecifier(c) || isFloatSpecifier(c) || c == b'c' || c == b's' || c == b'p' || c == b'%'
}

func matchTag(formatStr: String, percentPos: Int64, tag: String): Bool {
    let tagStart = percentPos + 1
    let tagEnd = tagStart + tag.size
    if (tagEnd > formatStr.size) {
        return false
    }
    return formatStr[tagStart..tagEnd] == tag
}

func skipFlags(formatStr: String, start: Int64): Int64 {
    var pos = start
    while (pos < formatStr.size && isFormatFlag(formatStr[pos])) {
        pos += 1
    }
    return pos
}

func skipDigits(formatStr: String, start: Int64): Int64 {
    var pos = start
    while (pos < formatStr.size && isDecimalDigit(formatStr[pos])) {
        pos += 1
    }
    return pos
}

func skipLengthModifiers(formatStr: String, start: Int64): Int64 {
    var pos = start
    while (pos < formatStr.size && isLengthModifier(formatStr[pos])) {
        pos += 1
    }
    return pos
}

// Skips flags, width, precision and length modifiers of a format specifier
// and returns the index of the conversion specifier.
func skipFormatModifiers(formatStr: String, start: Int64): Int64 {
    var pos = skipFlags(formatStr, start)
    pos = skipDigits(formatStr, pos)
    if (pos < formatStr.size && formatStr[pos] == b'.') {
        pos = skipDigits(formatStr, pos + 1)
    }
    return skipLengthModifiers(formatStr, pos)
}

// Parses the '%' placeholder starting at percentPos.
// Returns a placeholder that only consumes the '%' itself and no argument
// when the placeholder is invalid or incomplete.
func parsePlaceholder(formatStr: String, percentPos: Int64): FormatPlaceholder {
    let len = formatStr.size
    var showPriv = true
    var specPos = percentPos + 1
    if (specPos < len && formatStr[specPos] == b'{') {
        if (matchTag(formatStr, percentPos, "{public}")) {
            showPriv = false
            specPos += "{public}".size
        } else if (matchTag(formatStr, percentPos, "{private}")) {
            specPos += "{private}".size
        } else {
            return FormatPlaceholder(percentPos + 1, true, false)
        }
    }
    let convPos = skipFormatModifiers(formatStr, specPos)
    if (convPos >= len || !isFormatSpecifier(formatStr[convPos])) {
        return FormatPlaceholder(percentPos + 1, showPriv, false)
    }
    return FormatPlaceholder(convPos + 1, showPriv, formatStr[convPos] != b'%')
}

func resolvePlaceholderValue(showPriv: Bool, arg: String): String {
    if (showPriv && unsafe { FfiOHOSIsPrivateSwitchOn() }) {
        return "<private>"
    }
    return arg
}

func parseLogContent(formatStr: String, args: Array<String>): String {
    if (args.isEmpty()) {
        return formatStr
    }

    let len = formatStr.size
    var logContent: String = ""
    var count: Int64 = 0
    var pos: Int64 = 0
    var lastPos: Int64 = 0

    while (pos < len) {
        if (formatStr[pos] != b'%') {
            pos += 1
            continue
        }
        if (count >= args.size) {
            break
        }
        if (pos > lastPos) {
            logContent += formatStr[lastPos..pos]
        }
        let placeholder = parsePlaceholder(formatStr, pos)
        if (placeholder.consumesArg) {
            logContent += resolvePlaceholderValue(placeholder.showPriv, args[count])
            count += 1
        } else {
            logContent += "%"
        }
        pos = placeholder.endPos
        lastPos = pos
    }

    if (lastPos < len) {
        logContent += formatStr[lastPos..]
    }
    return logContent
}