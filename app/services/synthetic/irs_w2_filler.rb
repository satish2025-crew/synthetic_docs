# frozen_string_literal: true

require "prawn"
require "fileutils"
require "tempfile"
require "securerandom"

module Synthetic
  class IrsW2Filler
    TEMPLATE = Rails.root.join("templates", "irs", "w2.pdf")
    OUTPUT   = Rails.root.join("output", "synthetic_docs", "w2")

    PAGE_W = 612
    PAGE_H = 792

    # 🔧 GLOBAL ADJUSTMENT (already correct)
    Y_OFFSET = 74

    # 🎯 LOCAL MICRO-ADJUSTMENTS
    SSN_Y_ADJUST    = -6   # move SSN slightly DOWN
    AMOUNT_Y_ADJUST = -8   # move numeric boxes slightly DOWN

    # --------------------------------------------------
    # PUBLIC
    # --------------------------------------------------
    def self.generate
      raise "Template missing: #{TEMPLATE}" unless TEMPLATE.exist?

      FileUtils.mkdir_p(OUTPUT)

      data = sample_data
      ts   = Time.now.to_i
      out  = OUTPUT.join("w2_#{ts}.pdf")

      overlay = Tempfile.new(["w2_overlay", ".pdf"])

      build_overlay_pdf(overlay.path, data)
      merge_overlay(TEMPLATE, overlay.path, out)

      overlay.close!
      out
    end

    # --------------------------------------------------
    # SAMPLE DATA
    # --------------------------------------------------
    BOX12_CODES = %w[D E F G].freeze

    def self.sample_data
      rng = Random.new(SecureRandom.random_number(1_000_000))
      first_name, last_name = random_name(rng)
      city, state = random_city_state(rng)
      employer_city, employer_state = random_city_state(rng)

      wages = rng.rand(30_000..200_000)
      fed_tax = (wages * rng.rand(0.08..0.22)).round(2)
      ss_wages = [wages, 160_200].min
      ss_tax = (ss_wages * 0.062).round(2)
      med_wages = wages
      med_tax = (med_wages * 0.0145).round(2)

      {
        tax_year: Time.now.year.to_s,

        ssn: format("%03d-%02d-%04d", rng.rand(100..999), rng.rand(10..99), rng.rand(1000..9999)),
        ein: format("%02d-%07d", rng.rand(10..99), rng.rand(1_000_000..9_999_999)),

        employer: "#{random_company(rng)}\n#{street_line(rng)}\n#{employer_city}, #{employer_state} #{zip_code(rng)}",

        first_name: first_name,
        last_name: last_name,

        address: "#{street_line(rng)}\n#{city}, #{state} #{zip_code(rng)}",

        wages: money(wages),
        fed_tax: money(fed_tax),
        ss_wages: money(ss_wages),
        ss_tax: money(ss_tax),
        med_wages: money(med_wages),
        med_tax: money(med_tax),

        box12a_code: BOX12_CODES.sample(random: rng),
        box12a_amt: money(rng.rand(1_000..9_000))
      }
    end

    def self.street_line(rng)
      suffixes = %w[St Ave Rd Blvd Ln Way Dr Ct Pl].freeze
      "#{rng.rand(100..9999)} #{titleize(random_word(rng))} #{suffixes.sample(random: rng)}"
    end

    def self.random_city_state(rng)
      city = [titleize(random_word(rng)), titleize(random_word(rng))].sample(random: rng)
      state = Array.new(2) { rng.rand(65..90).chr }.join
      [city, state]
    end

    def self.random_name(rng)
      [titleize(random_word(rng)), titleize(random_word(rng))]
    end

    def self.random_company(rng)
      suffixes = ["LLC", "Inc", "Corp", "Group", "Partners"].freeze
      "#{titleize(random_word(rng))} #{titleize(random_word(rng))} #{suffixes.sample(random: rng)}"
    end

    def self.random_word(rng, min: 3, max: 8)
      length = rng.rand(min..max)
      Array.new(length) { rng.rand(97..122).chr }.join
    end

    def self.titleize(word)
      word[0].upcase + word[1..]
    end

    def self.zip_code(rng)
      format("%05d", rng.rand(10_000..99_999))
    end

    def self.money(value)
      format("%.2f", value)
    end

    # --------------------------------------------------
    # COORDINATES (TOP-LEFT BASED)
    # --------------------------------------------------
    def self.tl(x, y)
      [x, PAGE_H - y + Y_OFFSET]
    end

    COORDS = {
      ssn:        tl(165, 120),
      ein:        tl(165, 155),

      employer:   tl(40, 195),

      first_name: tl(40, 275),
      last_name:  tl(265, 275),

      address:    tl(40, 325),

      box1: tl(435, 145),
      box2: tl(555, 145),
      box3: tl(435, 190),
      box4: tl(555, 190),
      box5: tl(435, 235),
      box6: tl(555, 235),

      box12a_code: tl(405, 405),
      box12a_amt:  tl(475, 405),

      tax_year: tl(305, 670)
    }.freeze

    # --------------------------------------------------
    # OVERLAY PDF
    # --------------------------------------------------
    def self.build_overlay_pdf(path, d)
      Prawn::Document.generate(path, page_size: [PAGE_W, PAGE_H], margin: 0) do |pdf|
        pdf.font "Helvetica"
        pdf.font_size 9

        c = COORDS

        # SSN (adjusted)
        draw_text(pdf, d[:ssn], c[:ssn][0], c[:ssn][1] + SSN_Y_ADJUST)
        draw_text(pdf, d[:ein], *c[:ein])

        pdf.text_box(
          d[:employer],
          at: c[:employer],
          width: 360,
          height: 60,
          overflow: :shrink_to_fit
        )

        draw_text(pdf, d[:first_name], *c[:first_name])
        draw_text(pdf, d[:last_name],  *c[:last_name])

        pdf.text_box(
          d[:address],
          at: c[:address],
          width: 360,
          height: 60,
          overflow: :shrink_to_fit
        )

        # Amount boxes (adjusted)
        draw_amount(pdf, d[:wages],     *c[:box1])
        draw_amount(pdf, d[:fed_tax],   *c[:box2])
        draw_amount(pdf, d[:ss_wages],  *c[:box3])
        draw_amount(pdf, d[:ss_tax],    *c[:box4])
        draw_amount(pdf, d[:med_wages], *c[:box5])
        draw_amount(pdf, d[:med_tax],   *c[:box6])

        draw_text(pdf, d[:box12a_code], *c[:box12a_code])
        draw_amount(pdf, d[:box12a_amt], *c[:box12a_amt])

        # TAX YEAR
        pdf.font_size 22
        draw_text(pdf, d[:tax_year], *c[:tax_year])
      end
    end

    # --------------------------------------------------
    # DRAW HELPERS
    # --------------------------------------------------
    def self.draw_text(pdf, value, x, y)
      return if value.to_s.strip.empty?
      pdf.draw_text(value.to_s, at: [x, y])
    end

    def self.draw_amount(pdf, value, x, y)
      return if value.to_s.strip.empty?

      pdf.text_box(
        value.to_s,
        at: [x - 70, y + 12 + AMOUNT_Y_ADJUST],
        width: 70,
        height: 14,
        align: :right,
        valign: :center,
        overflow: :shrink_to_fit
      )
    end

    # --------------------------------------------------
    # MERGE
    # --------------------------------------------------
    def self.merge_overlay(template, overlay, out)
      system(
        "pdftk",
        template.to_s,
        "multistamp",
        overlay.to_s,
        "output",
        out.to_s
      ) || raise("pdftk merge failed")
    end
  end
end
