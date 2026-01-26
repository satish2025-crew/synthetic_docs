require "test_helper"
require "fileutils"
require "pathname"

describe Synthetic::GenerateSyntheticDocs do
  let(:temp_dir) { Dir.mktmpdir }
  let(:output_root) { Pathname.new(temp_dir).join("output") }
  let(:seed) { 12_345 }
  let(:year) { 2026 }

  before do
    FileUtils.rm_rf(output_root)
  end

  after do
    FileUtils.remove_entry(temp_dir)
  end

  it "generates degraded PDFs and random PDFs by default when types are provided" do
    w2_clean = Pathname.new(temp_dir).join("clean_w2.pdf")

    Synthetic::IrsW2Filler.stub(:generate, -> { File.write(w2_clean, "w2"); w2_clean }) do
      Synthetic::DocDegrader.stub(:degrade_pdf!,
                                  ->(input_pdf:, output_pdf:, seed: nil) do
                                    FileUtils.mkdir_p(File.dirname(output_pdf))
                                    File.write(output_pdf, "#{input_pdf}-#{seed}")
                                    output_pdf
                                  end) do
        Synthetic::RandomPdfGenerator.stub(:generate,
                                           ->(output:, rng: nil) do
                                             FileUtils.mkdir_p(File.dirname(output))
                                             File.write(output, "random")
                                             output
                                           end) do
          outputs = described_class.call(
            count: 1,
            seed: seed,
            year: year,
            output_root: output_root,
            types: [:w2]
          )

          assert_equal 1, outputs[:w2].size
          assert_equal 1, outputs[:misc].size
          assert File.exist?(outputs[:w2].first)
          assert File.exist?(outputs[:misc].first)
        end
      end
    end
  end
end

