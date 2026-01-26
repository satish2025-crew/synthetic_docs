namespace :synthetic do
    desc "Generate synthetic W-2 using real template"
    task :w2, [:year] => :environment do |_t, args|
      year = (args[:year] || Date.today.year - 1).to_i
      output = "output/synthetic_docs/w2_#{year}.pdf"
  
      data = Synthetic::Data.w2(year: year)
      Synthetic::W2Filler.generate(output: output, data: data)
  
      puts "✅ Generated #{output}"
    end
  
    desc "Generate synthetic paystub"
    task :paystub => :environment do
      output = "output/synthetic_docs/paystub_#{Date.today}.pdf"
  
      data = Synthetic::Data.paystub
      Synthetic::PaystubFiller.generate(output: output, data: data)
  
      puts "✅ Generated #{output}"
    end
  end
  