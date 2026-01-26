# frozen_string_literal: true

require "fileutils"

namespace :synthetic do
  desc "Generate batch of synthetic W-2 PDFs (default: 1000)"
  task :batch_w2, [:count, :year, :seed] => :environment do |_t, args|
    count = (args[:count] || 1000).to_i
    year  = (args[:year]  || Date.today.year - 1).to_i
    seed  = (args[:seed]  || 12345).to_i

    srand(seed)

    output_dir = "output/synthetic_docs/w2/#{year}"
    FileUtils.mkdir_p(output_dir)

    puts "▶ Generating #{count} synthetic W-2s for #{year}"
    puts "▶ Seed: #{seed}"
    puts "▶ Output: #{output_dir}"

    count.times do |i|
      data = Synthetic::Data.w2(year: year)

      file = File.join(
        output_dir,
        format("w2_%04d_%s.pdf", i + 1, data[:employee_ssn].gsub("-", ""))
      )

      Synthetic::W2Filler.generate(
        output: file,
        data: data
      )

      puts "  ✔ #{File.basename(file)}" if (i + 1) % 100 == 0
    end

    puts "✅ Batch complete"
  end

  desc "Generate batch of synthetic paystubs"
  task :batch_paystub, [:count, :seed] => :environment do |_t, args|
    count = (args[:count] || 1000).to_i
    seed  = (args[:seed]  || 12345).to_i

    srand(seed)

    output_dir = "output/synthetic_docs/paystubs"
    FileUtils.mkdir_p(output_dir)

    puts "▶ Generating #{count} synthetic paystubs"

    count.times do |i|
        data = Synthetic::Data.paystub

        file = File.join(
        output_dir,
        format("paystub_%04d_%s.pdf", i + 1, data[:employee_id])
        )

        Synthetic::PaystubFiller.generate(
        output: file,
        data: data
        )

        puts "  ✔ #{File.basename(file)}" if (i + 1) % 100 == 0
    end

    puts "✅ Batch complete"
  end

end
