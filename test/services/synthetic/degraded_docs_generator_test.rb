require "test_helper"
require "fileutils"
require "pathname"

describe Synthetic::DegradedDocsGenerator do
  let(:temp_dir) { Dir.mktmpdir }
  let(:output_root) { Pathname.new(temp_dir).join("output") }
  let(:count) { 2 }
  let(:seed) { 12_345 }
  let(:year) { 2026 }

  before do
    FileUtils.rm_rf(output_root)
  end

  after do
    FileUtils.remove_entry(temp_dir)
  end

  it "creates degraded files per doc type and deletes clean inputs" do
    w2_clean = Pathname.new(temp_dir).join("clean_w2.pdf")
    irs1099_clean = Pathname.new(temp_dir).join("clean_1099.pdf")
    irs1040_clean = Pathname.new(temp_dir).join("clean_1040.pdf")

    Synthetic::IrsW2Filler.stub(:generate, -> { File.write(w2_clean, "w2"); w2_clean }) do
      Synthetic::Irs1099Filler.stub(:generate, ->(year:) { File.write(irs1099_clean, year.to_s); irs1099_clean }) do
        Synthetic::Irs1040Filler.stub(:generate, -> { File.write(irs1040_clean, "1040"); irs1040_clean }) do
          Synthetic::DocDegrader.stub(:degrade_pdf!,
                                      ->(input_pdf:, output_pdf:, seed: nil) do
                                        FileUtils.mkdir_p(File.dirname(output_pdf))
                                        File.write(output_pdf, "#{input_pdf}-#{seed}")
                                        output_pdf
                                      end) do
            outputs = described_class.call(
              count: count,
              seed: seed,
              year: year,
              output_root: output_root
            )

            assert_equal count, outputs[:w2].size
            assert_equal count, outputs[:irs1099].size
            assert_equal count, outputs[:irs1040].size

            outputs.values.flatten.each do |path|
              assert File.exist?(path), "Expected degraded output to exist: #{path}"
            end

            refute File.exist?(w2_clean), "Expected clean W-2 to be deleted"
            refute File.exist?(irs1099_clean), "Expected clean 1099 to be deleted"
            refute File.exist?(irs1040_clean), "Expected clean 1040 to be deleted"
          end
        end
      end
    end
  end

  it "only runs the requested types" do
    w2_clean = Pathname.new(temp_dir).join("clean_w2.pdf")

    Synthetic::Irs1099Filler.stub(:generate, ->(*) { raise "1099 should not run" }) do
      Synthetic::Irs1040Filler.stub(:generate, -> { raise "1040 should not run" }) do
        Synthetic::IrsW2Filler.stub(:generate, -> { File.write(w2_clean, "w2"); w2_clean }) do
          Synthetic::DocDegrader.stub(:degrade_pdf!,
                                      ->(input_pdf:, output_pdf:, seed: nil) do
                                        FileUtils.mkdir_p(File.dirname(output_pdf))
                                        File.write(output_pdf, "#{input_pdf}-#{seed}")
                                        output_pdf
                                      end) do
            outputs = described_class.call(
              count: 1,
              seed: seed,
              year: year,
              output_root: output_root,
              types: :w2
            )

            assert_equal 1, outputs[:w2].size
            refute outputs.key?(:irs1099), "Expected 1099 outputs to be skipped"
            refute outputs.key?(:irs1040), "Expected 1040 outputs to be skipped"
          end
        end
      end
    end
  end
end

