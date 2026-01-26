# frozen_string_literal: true

require "fileutils"
require "securerandom"
require "tmpdir"

module Synthetic
  class DocDegrader
    DPI = 200

    def self.degrade_pdf!(input_pdf:, output_pdf:, seed: nil)
      input_pdf  = input_pdf.to_s
      output_pdf = output_pdf.to_s

      raise "Missing input PDF" unless File.exist?(input_pdf)
      FileUtils.mkdir_p(File.dirname(output_pdf))

      rng = seed ? Random.new(seed.to_i) : Random.new

      Dir.mktmpdir("synthetic_degrade") do |dir|
        png  = File.join(dir, "page.png")
        jpg  = File.join(dir, "page.jpg")

        # -------------------------------
        # 1) PDF → PNG
        # -------------------------------
        system(
          "pdftoppm",
          "-r", DPI.to_s,
          "-singlefile",
          "-png",
          input_pdf,
          File.join(dir, "page")
        ) || raise("pdftoppm failed")

        raise "Rasterization failed" unless File.exist?(png)

        # -------------------------------
        # 2) FORCE VISIBLE RANDOM EFFECT
        # -------------------------------
        effect = rng.rand(1..6)

        rotate   = rng.rand(-2.5..2.5).round(2)
        blur     = rng.rand(0.6..1.6).round(2)
        quality  = rng.rand(45..75)
        noise    = rng.rand(2..6)
        crop     = rng.rand(92..96)

        cmd = ["magick", png]

        # Always rotate a bit (phones do this)
        cmd += ["-background", "white", "-rotate", rotate.to_s]

        # Safe crop (never kill top)
        cmd += [
          "-gravity", "center",
          "-crop", "#{crop}%x#{crop}%+0+0",
          "+repage"
        ]

        case effect
        when 1
          # HEAVY JPEG RECOMPRESSION (WhatsApp / email)
          cmd += ["-sampling-factor", "4:2:0"]

        when 2
          # MOTION BLUR (hand shake)
          cmd += ["-motion-blur", "0x#{blur}+90"]

        when 3
          # GAUSSIAN BLUR (out of focus)
          cmd += ["-blur", "0x#{blur}"]

        when 4
          # CAMERA SHADOW
          cmd += [
            "(",
              "+clone",
              "-background", "black",
              "-shadow", "80x12+10+10",
            ")",
            "+swap",
            "-background", "white",
            "-layers", "merge",
            "+repage"
          ]

        when 5
          # SCANNER GRAY + NOISE
          cmd += ["-colorspace", "Gray"]
          cmd += ["-attenuate", noise.to_s, "+noise", "Gaussian"]

        when 6
          # UNEVEN LIGHTING
          cmd += [
            "(",
              "-size", "1000x1400",
              "radial-gradient:white-transparent",
            ")",
            "-compose", "multiply",
            "-composite"
          ]
        end

        # Always degrade quality
        cmd += ["-strip", "-quality", quality.to_s, jpg]

        system(*cmd) || raise("ImageMagick failed")

        raise "Blank degraded image" if File.size(jpg) < 8_000

        # -------------------------------
        # 3) JPG → PDF
        # -------------------------------
        system("magick", jpg, output_pdf) ||
          raise("PDF rebuild failed")

        raise "Blank degraded PDF" if File.size(output_pdf) < 15_000

        output_pdf
      end
    end
  end
end
