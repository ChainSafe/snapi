const std = @import("std");
const snappy = @import("snappy");
const napi = @import("napi");

comptime {
    napi.module.register(registerModule);
}

fn registerModule(env: napi.Env, value: napi.Value) anyerror!void {
    try value.setNamedProperty("compress", try env.createFunction("compress", 2, void, compress, @constCast(&{})));
    try value.setNamedProperty("uncompress", try env.createFunction("uncompress", 2, void, uncompress, @constCast(&{})));
    try value.setNamedProperty("maxCompressedLength", try env.createFunction("maxCompressedLength", 1, void, maxCompressedLength, @constCast(&{})));
    try value.setNamedProperty("uncompressedLength", try env.createFunction("uncompressedLength", 1, void, uncompressedLength, @constCast(&{})));
    try value.setNamedProperty("validateCompressedBuffer", try env.createFunction("validateCompressedBuffer", 1, void, validateCompressedBuffer, @constCast(&{})));
}

fn getArgUint8Array(info: napi.CallbackInfo(void), index: usize) !napi.Value.TypedarrayInfo {
    const arg = info.arg(index);
    const typedArrayInfo = try arg.getTypedarrayInfo();
    if (typedArrayInfo.array_type != napi.value_types.TypedarrayType.uint8) {
        return error.InvalidArg;
    }
    return typedArrayInfo;
}

fn compress(env: napi.Env, info: napi.CallbackInfo(void)) napi.Value {
    const input = getArgUint8Array(info, 0) catch {
        env.throwError("InvalidArg", "Input must be a Uint8Array") catch {};
        return napi.Value.nullptr;
    };

    const output = getArgUint8Array(info, 1) catch {
        env.throwError("InvalidArg", "Compressed must be a Uint8Array") catch {};
        return napi.Value.nullptr;
    };

    const len = snappy.compress(input.data, output.data) catch |err| {
        env.throwError(@errorName(err), "Failed to compress input") catch {};
        return napi.Value.nullptr;
    };

    if (len > std.math.maxInt(u32)) {
        env.throwError("RangeError", "Compressed length exceeds maximum uint32 value") catch {};
        return napi.Value.nullptr;
    }

    return env.createUint32(@intCast(len)) catch {
        env.throwError("Unknown", "Failed to create uint32 value") catch {};
        return napi.Value.nullptr;
    };
}

fn uncompress(env: napi.Env, info: napi.CallbackInfo(void)) napi.Value {
    const input = getArgUint8Array(info, 0) catch {
        env.throwError("InvalidArg", "Compressed must be a Uint8Array") catch {};
        return napi.Value.nullptr;
    };

    const output = getArgUint8Array(info, 1) catch {
        env.throwError("InvalidArg", "Uncompressed must be a Uint8Array") catch {};
        return napi.Value.nullptr;
    };

    const len = snappy.uncompress(input.data, output.data) catch |err| {
        env.throwError(@errorName(err), "Failed to uncompress input") catch {};
        return napi.Value.nullptr;
    };

    if (len > std.math.maxInt(u32)) {
        env.throwError("RangeError", "True uncompressed length exceeds maximum uint32 value") catch {};
        return napi.Value.nullptr;
    }

    return env.createUint32(@intCast(len)) catch {
        env.throwError("Unknown", "Failed to create uint32 value") catch {};
        return napi.Value.nullptr;
    };
}

fn maxCompressedLength(env: napi.Env, info: napi.CallbackInfo(void)) napi.Value {
    const input = info.arg(0).getValueUint32() catch {
        env.throwError("InvalidArg", "Source length must be a uint32") catch {};
        return napi.Value.nullptr;
    };

    const output = snappy.maxCompressedLength(input);

    if (output > std.math.maxInt(u32)) {
        env.throwError("RangeError", "Compressed length exceeds maximum uint32 value") catch {};
        return napi.Value.nullptr;
    }

    return env.createUint32(@intCast(output)) catch {
        env.throwError("Unknown", "Failed to create uint32 value") catch {};
        return napi.Value.nullptr;
    };
}

fn uncompressedLength(env: napi.Env, info: napi.CallbackInfo(void)) napi.Value {
    const input = getArgUint8Array(info, 0) catch {
        env.throwError("InvalidArg", "Compressed must be a Uint8Array") catch {};
        return napi.Value.nullptr;
    };

    const len = snappy.uncompressedLength(input.data) catch |err| {
        env.throwError(@errorName(err), "Failed to get uncompressed length") catch {};
        return napi.Value.nullptr;
    };

    if (len > std.math.maxInt(u32)) {
        env.throwError("RangeError", "Uncompressed length exceeds maximum uint32 value") catch {};
        return napi.Value.nullptr;
    }

    return env.createUint32(@intCast(len)) catch {
        env.throwError("Unknown", "Failed to create uint32 value") catch {};
        return napi.Value.nullptr;
    };
}

fn validateCompressedBuffer(env: napi.Env, info: napi.CallbackInfo(void)) napi.Value {
    const input = getArgUint8Array(info, 0) catch {
        env.throwError("InvalidArg", "Compressed must be a Uint8Array") catch {};
        return napi.Value.nullptr;
    };

    snappy.validateCompressedBuffer(input.data) catch |err| {
        env.throwError(@errorName(err), "Failed to validate compressed buffer") catch {};
        return napi.Value.nullptr;
    };

    return env.getUndefined() catch {
        env.throwError("Unknown", "Failed to create undefined value") catch {};
        return napi.Value.nullptr;
    };
}
