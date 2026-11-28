# Third-party notices

`tests/data/external_real_format.json` contains test SMS (with their expected values) copied from these MIT-licensed projects. Account numbers and names in them were masked or invented by their authors.

| Source | Licence | Copyright |
|---|---|---|
| [harshsingh-io/indian-bank-sms-parser](https://github.com/harshsingh-io/indian-bank-sms-parser) (`tests/fixtures/`) | MIT | (c) 2026 Harsh Singh |
| [manojrajm/KaasuPilot](https://github.com/manojrajm/KaasuPilot) (`scripts/test-sms-parser.mts`) | MIT | (c) 2015-present 650 Industries, Inc. (aka Expo), as stated in that repository's LICENSE |
| [akshar2324/txnparse](https://github.com/akshar2324/txnparse) (`src/main/resources/txnparse/rules/*.json`) | MIT | (c) 2026 Akshar and txnparse contributors |

Each is used under the MIT License:

> Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:
>
> The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.
>
> THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

**Clean-room note.** No source code from PennyWise (AGPL-3.0) or any other parser was copied into `koin/`. `tests/test_pennywise_bug_hunt.py` holds synthetic SMS written to reproduce bugs found while studying PennyWise. It contains no PennyWise code or data.
