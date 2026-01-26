require "fileutils"
require "tempfile"

module Synthetic
  class Irs1099Filler
    TEMPLATE = Rails.root.join("templates", "irs", "1099.pdf")
    OUTPUT   = Rails.root.join("output", "synthetic_docs", "1099")

    def self.generate(year: Time.now.year)
      FileUtils.mkdir_p(OUTPUT)

      ts       = Time.now.to_i
      fdf_path = OUTPUT.join("1099_#{ts}.fdf")
      pdf_path = OUTPUT.join("1099_#{ts}.pdf")

      data = Irs1099DataGenerator.generate(year: year)

      write_fdf(fdf_path, map_copy_b(data))

      success = system(
        "pdftk",
        TEMPLATE.to_s,
        "fill_form",
        fdf_path.to_s,
        "output",
        pdf_path.to_s
      )

      raise "pdftk failed" unless success
      raise "PDF not created" unless File.exist?(pdf_path)

      pdf_path
    end

    # --------------------------------------------------
    # COPY B FIELD MAPPING (RECIPIENT COPY)
    # --------------------------------------------------
    def self.map_copy_b(d)
      {
        # Header
        "topmostSubform[0].CopyB[0].CopyHeader[0].CalendarYear[0].f2_1[0]" => d[:year],

        # Recipient
        "topmostSubform[0].CopyB[0].LeftColumn[0].f2_5[0]" => d[:recipient_name],
        "topmostSubform[0].CopyB[0].LeftColumn[0].f2_6[0]" => d[:recipient_address],
        "topmostSubform[0].CopyB[0].LeftColumn[0].f2_7[0]" => d[:recipient_city_state_zip],
        "topmostSubform[0].CopyB[0].LeftColumn[0].f2_4[0]" => d[:recipient_tin],

        # Payer
        "topmostSubform[0].CopyB[0].LeftColumn[0].f2_2[0]" => d[:payer_name_address],
        "topmostSubform[0].CopyB[0].LeftColumn[0].f2_3[0]" => d[:payer_tin],

        # Amount boxes
        "topmostSubform[0].CopyB[0].RightColumn[0].f2_11[0]" => d[:other_income],
        "topmostSubform[0].CopyB[0].RightColumn[0].f2_12[0]" => d[:federal_tax],
        "topmostSubform[0].CopyB[0].RightColumn[0].f2_9[0]"  => d[:rents],
        "topmostSubform[0].CopyB[0].RightColumn[0].f2_10[0]" => d[:royalties]
      }
    end

    # --------------------------------------------------
    # FDF WRITER (CORRECT FORMAT)
    # --------------------------------------------------
    def self.write_fdf(path, fields)
      File.open(path, "w") do |f|
        f.puts "%FDF-1.2"
        f.puts "1 0 obj"
        f.puts "<< /FDF << /Fields ["

        fields.each do |name, value|
          escaped = value.to_s.gsub("\\", "\\\\").gsub("(", "\\(").gsub(")", "\\)")
          f.puts "<< /T (#{name}) /V (#{escaped}) >>"
        end

        f.puts "] >> >>"
        f.puts "endobj"
        f.puts "trailer"
        f.puts "<< /Root 1 0 R >>"
        f.puts "%%EOF"
      end
    end
  end
end
