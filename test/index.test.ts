import {describe, it, expect} from "vitest";
import {compress, uncompress, maxCompressedLength, uncompressedLength, validateCompressedBuffer} from "../src/index.js";
import * as snappyjs from "snappyjs";

describe("cross-implementation tests", () => {
  const loremIpsum = Uint8Array.from(Buffer.from(
    "Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut"
  ));

  it("compress", () => {
    const input = loremIpsum;
    const compressed = new Uint8Array(maxCompressedLength(input.length));
    const compressedLen = compress(input, compressed);
    const snappyJsUncompressed = snappyjs.uncompress(compressed.subarray(0, compressedLen));
    expect(snappyJsUncompressed).toEqual(input);
  });

  it("uncompress", () => {
    const compressed = snappyjs.compress(loremIpsum);
    const uncompressed = new Uint8Array(uncompressedLength(compressed));
    const uncompressedLen = uncompress(compressed, uncompressed);
    expect(uncompressed.subarray(0, uncompressedLen)).toEqual(loremIpsum);
  });

  it("validateCompressedBuffer", () => {
    const compressed = snappyjs.compress(loremIpsum);
    expect(() => validateCompressedBuffer(compressed)).not.toThrow();
  });
});
