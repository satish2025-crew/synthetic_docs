# frozen_string_literal: true

require "fileutils"

module Synthetic
  class GenerateSyntheticDocs
    DEFAULT_OUTPUT_ROOT = Rails.root.join("output", "synthetic_docs")

    def self.call(count: 1, seed: Time.now.to_i, year: Time.now.year, output_root: DEFAULT_OUTPUT_ROOT, types: nil)
      new(
        count: count,
        seed: seed,
        year: year,
        output_root: output_root,
        types: types
      ).call
    end

    def initialize(count:, seed:, year:, output_root:, types:)
      @count = count.to_i
      @year = year.to_i
      @rng = Random.new(seed.to_i)
      @output_root = output_root
      @types = normalize_types(types)
    end

    def call
      outputs = TYPES.each_with_object({}) { |type, hash| hash[type] = [] }

      output_dirs = {
        w2: output_root.join("w2"),
        irs1099: output_root.join("1099"),
        irs1040: output_root.join("1040"),
        misc: output_root.join("misc")
      }

      output_dirs.slice(*types).values.each { |dir| FileUtils.mkdir_p(dir) }

      count.times do |i|
        index = i + 1
        stamp = "#{Time.now.to_i}_#{format('%04d', index)}"

        if types.include?(:w2)
          outputs[:w2] << generate_degraded(
            clean: Synthetic::IrsW2Filler.generate,
            output: output_dirs[:w2].join("w2_messy_#{stamp}.pdf")
          )
        end

        if types.include?(:irs1099)
          outputs[:irs1099] << generate_degraded(
            clean: Synthetic::Irs1099Filler.generate(year: year),
            output: output_dirs[:irs1099].join("1099_messy_#{stamp}.pdf")
          )
        end

        if types.include?(:irs1040)
          outputs[:irs1040] << generate_degraded(
            clean: Synthetic::Irs1040Filler.generate,
            output: output_dirs[:irs1040].join("1040_messy_#{stamp}.pdf")
          )
        end

        outputs[:misc] << Synthetic::RandomPdfGenerator.generate(
          output: output_dirs[:misc].join("random_#{stamp}.pdf"),
          rng: rng
        )
      end

      outputs.slice(*types)
    end

    private

    TYPES = %i[w2 irs1099 irs1040 misc].freeze

    KEEP_CLEAN_CHANCE = 0.1

    attr_reader :count, :year, :rng, :output_root, :types

    def normalize_types(types)
      return TYPES if types.nil?

      Array(types).map(&:to_sym).tap do |values|
        unknown = values - TYPES
        raise ArgumentError, "Unknown types: #{unknown.join(', ')}" if unknown.any?
      end
    end

    def generate_degraded(clean:, output:)
      Synthetic::DocDegrader.degrade_pdf!(
        input_pdf: clean,
        output_pdf: output,
        seed: rng.rand(100_000)
      )

      keep_clean = rng.rand < KEEP_CLEAN_CHANCE
      File.delete(clean.to_s) if File.exist?(clean.to_s) && !keep_clean

      output
    end
  end
end

