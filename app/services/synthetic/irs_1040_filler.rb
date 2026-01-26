module Synthetic
  class Irs1040Filler
    TEMPLATE = Rails.root.join("templates/irs/f1040.pdf")
    OUTPUT   = Rails.root.join("output/synthetic_docs/1040")

    def self.generate
      FileUtils.mkdir_p(OUTPUT)
      data = Irs1040DataGenerator.generate

      fields = {}
      Irs1040FieldMap::ALL.each do |key, pdf|
        fields[pdf] = data[key] if data[key]
      end

      fdf = Irs1040FdfBuilder.build(fields)
      ts = Time.now.to_i

      fdf_path = OUTPUT.join("data_#{ts}.fdf")
      pdf_path = OUTPUT.join("filled_1040_#{ts}.pdf")

      File.write(fdf_path, fdf)

      system("pdftk", TEMPLATE.to_s, "fill_form", fdf_path.to_s,
             "output", pdf_path.to_s, "flatten")

      pdf_path
    end
  end
end
