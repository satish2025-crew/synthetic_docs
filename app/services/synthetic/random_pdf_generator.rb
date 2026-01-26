# frozen_string_literal: true

require "fileutils"
require "prawn"

module Synthetic
  class RandomPdfGenerator
    def self.generate(output:, rng: Random.new)
      new(output: output, rng: rng).generate
    end

    def initialize(output:, rng:)
      @output = output
      @rng = rng
    end

    def generate
      FileUtils.mkdir_p(File.dirname(output))

      Prawn::Document.generate(output) do |pdf|
        pdf.font "Helvetica"
        draw_header(pdf)
        draw_content_blocks(pdf)
        draw_footer(pdf)
      end

      output
    end

    private

    attr_reader :output, :rng

    THEMES = [
      "Birthday Card",
      "Thank You Note",
      "Friendly Reminder",
      "Travel Itinerary",
      "Event Invite"
    ].freeze

    def title
      THEMES.sample(random: rng)
    end

    def body
      lines = rng.rand(4..8)
      Array.new(lines) { sentence }.join("\n")
    end

    def footer
      "Ref: #{random_token}"
    end

    def draw_header(pdf)
      pdf.fill_color "F2F4F8"
      pdf.fill_rectangle([0, pdf.cursor + 36], pdf.bounds.width, 60)
      pdf.fill_color "000000"
      pdf.font_size 20
      pdf.text title, align: :center
      pdf.move_down 16
    end

    def draw_content_blocks(pdf)
      pdf.stroke_color "B0B7C3"
      pdf.line_width 1

      box_height = 140
      2.times do |i|
        y = pdf.cursor - (i * (box_height + 16))
        pdf.stroke_rectangle([0, y], pdf.bounds.width, box_height)

        pdf.bounding_box([12, y - 12], width: pdf.bounds.width - 24, height: box_height - 24) do
          pdf.fill_color "E8EEF7"
          pdf.fill_rectangle([0, pdf.cursor], 120, 60)
          pdf.fill_color "000000"
          pdf.font_size 12
          pdf.text body, align: :left
        end
      end
    end

    def draw_footer(pdf)
      pdf.move_down 12
      pdf.font_size 10
      pdf.text footer, align: :right
    end

    def sentence
      words = rng.rand(6..12)
      line = Array.new(words) { random_word }.join(" ")
      line[0] = line[0].upcase
      "#{line}."
    end

    def random_word(min: 3, max: 9)
      length = rng.rand(min..max)
      Array.new(length) { rng.rand(97..122).chr }.join
    end

    def random_token
      Array.new(10) { rng.rand(0..9) }.join
    end
  end
end

