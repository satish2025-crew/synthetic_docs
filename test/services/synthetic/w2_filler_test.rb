require "test_helper"
require "fileutils"
require "tmpdir"

describe Synthetic::W2Filler do
  let(:year) { 2024 }
  let(:data) { Synthetic::Data.w2(year: year) }
  let(:temp_dir) { Dir.mktmpdir }
  let(:output_path) { File.join(temp_dir, "nested", "w2.pdf") }

  before do
    FileUtils.rm_rf(File.dirname(output_path))
  end

  after do
    FileUtils.remove_entry(temp_dir)
  end

  it "writes the PDF when the output directory is missing" do
    Synthetic::W2Filler.generate(output: output_path, data: data)

    assert File.exist?(output_path)
  end
end


