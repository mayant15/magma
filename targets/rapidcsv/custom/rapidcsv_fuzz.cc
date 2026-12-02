// AI use disclosure: this file was created/edited by Claude Sonnet 5.5 (Anthropic), via the Claude Code agent harness (Claude Agent SDK).
// libFuzzer-style harness for rapidcsv, driven by AFL++ (libAFLDriver.a).
//
// The first two input bytes select the parser configuration, the remainder is
// the CSV document. Surface covered:
//   1. Document(istream&, LabelParams, SeparatorParams, ConverterParams,
//      LineReaderParams) with varying separators/quoting/trim/comments
//   2. Column / row / cell getters (string, int, double, with converters)
//   3. Label lookups by name
//   4. Mutation: Set/Insert/Remove column/row, Set cell
//   5. Save to an in-memory stream and reload (round trip)

#include <cstddef>
#include <cstdint>
#include <exception>
#include <sstream>
#include <string>
#include <vector>

#include "rapidcsv.h"

static const char kSeparators[] = {',', ';', '\t', '|'};

static void exercise(rapidcsv::Document& doc, bool hasColLabels, bool hasRowLabels)
{
  const size_t cols = doc.GetColumnCount();
  const size_t rows = doc.GetRowCount();
  const size_t maxCols = cols < 8 ? cols : 8;
  const size_t maxRows = rows < 8 ? rows : 8;

  if (hasColLabels)
  {
    for (const std::string& name : doc.GetColumnNames())
    {
      try { (void)doc.GetColumnIdx(name); (void)doc.GetColumn<std::string>(name); }
      catch (const std::exception&) {}
    }
  }
  if (hasRowLabels)
  {
    for (const std::string& name : doc.GetRowNames())
    {
      try { (void)doc.GetRowIdx(name); (void)doc.GetRow<std::string>(name); }
      catch (const std::exception&) {}
    }
  }

  for (size_t c = 0; c < maxCols; ++c)
  {
    try { (void)doc.GetColumn<std::string>(c); } catch (const std::exception&) {}
    try { (void)doc.GetColumn<int>(c); } catch (const std::exception&) {}
    try { (void)doc.GetColumn<double>(c); } catch (const std::exception&) {}
    try { (void)doc.GetColumn<long long>(c); } catch (const std::exception&) {}
  }
  for (size_t r = 0; r < maxRows; ++r)
  {
    try { (void)doc.GetRow<std::string>(r); } catch (const std::exception&) {}
    try { (void)doc.GetRow<int>(r); } catch (const std::exception&) {}
    try { (void)doc.GetRow<double>(r); } catch (const std::exception&) {}
  }
  for (size_t c = 0; c < maxCols; ++c)
  {
    for (size_t r = 0; r < maxRows; ++r)
    {
      try { (void)doc.GetCell<std::string>(c, r); } catch (const std::exception&) {}
      try { (void)doc.GetCell<int>(c, r); } catch (const std::exception&) {}
      try { (void)doc.GetCell<unsigned>(c, r); } catch (const std::exception&) {}
      try { (void)doc.GetCell<double>(c, r); } catch (const std::exception&) {}
      try { (void)doc.GetCell<float>(c, r); } catch (const std::exception&) {}
      try { (void)doc.GetCell<char>(c, r); } catch (const std::exception&) {}
    }
  }

  // Mutation
  try { doc.SetCell<int>(0, 0, 42); } catch (const std::exception&) {}
  try { doc.SetCell<std::string>(maxCols, maxRows, "a,\"b\"\n"); } catch (const std::exception&) {}
  try { doc.SetColumn<double>(0, std::vector<double>(3, 1.5)); } catch (const std::exception&) {}
  try { doc.SetRow<std::string>(0, std::vector<std::string>(3, "x")); } catch (const std::exception&) {}
  try { doc.InsertColumn<int>(0, std::vector<int>(2, 7), "inserted"); } catch (const std::exception&) {}
  try { doc.InsertRow<int>(0, std::vector<int>(2, 7), "inserted"); } catch (const std::exception&) {}
  try { doc.RemoveColumn(0); } catch (const std::exception&) {}
  try { doc.RemoveRow(0); } catch (const std::exception&) {}
  if (hasColLabels)
  {
    try { doc.SetColumnName(0, "renamed"); } catch (const std::exception&) {}
  }
  if (hasRowLabels)
  {
    try { doc.SetRowName(0, "renamed"); } catch (const std::exception&) {}
  }
}

extern "C" int LLVMFuzzerTestOneInput(const uint8_t* data, size_t size)
{
  if (size < 2)
  {
    return 0;
  }

  const uint8_t cfg = data[0];
  const uint8_t cfg2 = data[1];
  const std::string input(reinterpret_cast<const char*>(data + 2), size - 2);

  const int colLabelIdx = (cfg & 1) ? 0 : -1;
  const int rowLabelIdx = (cfg & 2) ? 0 : -1;
  const char sep = kSeparators[(cfg >> 2) & 3];
  const bool trim = (cfg >> 4) & 1;
  const bool quotedLinebreaks = (cfg >> 5) & 1;
  const bool autoQuote = (cfg2 & 1) == 0;
  const bool skipComments = (cfg2 >> 1) & 1;
  const bool skipEmpty = (cfg2 >> 2) & 1;
  const bool defaultConv = (cfg2 >> 3) & 1;

  try
  {
    std::stringstream ss(input);
    rapidcsv::Document doc(ss,
                           rapidcsv::LabelParams(colLabelIdx, rowLabelIdx),
                           rapidcsv::SeparatorParams(sep, trim, false /* hasCR */,
                                                     quotedLinebreaks, autoQuote),
                           rapidcsv::ConverterParams(defaultConv),
                           rapidcsv::LineReaderParams(skipComments, '#', skipEmpty));

    exercise(doc, colLabelIdx >= 0, rowLabelIdx >= 0);

    // Round trip: save and reload
    std::stringstream out;
    doc.Save(out);
    out.seekg(0);
    rapidcsv::Document doc2(out,
                            rapidcsv::LabelParams(colLabelIdx, rowLabelIdx),
                            rapidcsv::SeparatorParams(sep, trim, false, quotedLinebreaks, autoQuote),
                            rapidcsv::ConverterParams(defaultConv),
                            rapidcsv::LineReaderParams(skipComments, '#', skipEmpty));
    (void)doc2.GetColumnCount();
    (void)doc2.GetRowCount();
  }
  catch (const std::exception&)
  {
    // Invalid documents / out-of-range accesses are reported via exceptions.
  }

  return 0;
}
