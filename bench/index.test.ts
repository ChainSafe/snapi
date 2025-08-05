import { randomBytes } from "node:crypto";
import {describe, bench} from "@chainsafe/benchmark";

import * as snapi from "../src/index.js";
import * as snappy from "snappy";
import * as snappyjs from "snappyjs";
import * as snappyWasm from "@chainsafe/snappy-wasm";

describe("compress", () => {
  const msgLens = [
    100,
    200,
    300,
    400,
    500,
    1000,
    10000, // 100000,
  ];
  const loremIpsum = Uint8Array.from(Buffer.from(
    "Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut"
  ));

  for (const msgLen of msgLens) {
    const input = new Uint8Array(randomBytes(msgLen));

    bench(`${msgLen} bytes - compress - snapi`, () => {
      const compressed = Buffer.allocUnsafe(snapi.maxCompressedLength(input.length));
      const len = snapi.compress(loremIpsum, compressed);
      return compressed.subarray(0, len);
    });

    bench(`${msgLen} bytes - compress - snappy`, () => {
      const compressed = snappy.compressSync(loremIpsum);
      return compressed;
    });

    bench(`${msgLen} bytes - compress - snappyjs`, () => {
      const compressed = snappyjs.compress(loremIpsum);
      return compressed;
    });

    bench(`${msgLen} bytes - compress - snappy-wasm`, () => {
      const compressed = snappyWasm.compress(loremIpsum);
      return compressed;
    });
  }
});