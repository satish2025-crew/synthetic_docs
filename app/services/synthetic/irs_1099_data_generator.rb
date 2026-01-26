module Synthetic
    class Irs1099DataGenerator
      FIRST_NAMES = %w[John Jane Michael Sarah David Emily Robert Linda Daniel Sophia]
      LAST_NAMES  = %w[Smith Johnson Brown Taylor Anderson Thomas Jackson White Harris Martin]
      STREETS     = ["Main St", "Oak Ave", "Maple Dr", "Cedar Rd", "Elm St"]
      CITIES      = ["Austin, TX", "Raleigh, NC", "San Jose, CA", "Seattle, WA"]
  
      def self.generate(year:)
        first = FIRST_NAMES.sample
        last  = LAST_NAMES.sample
  
        {
          year: year.to_s,
          recipient_name: "#{first} #{last}",
          recipient_address: "#{rand(100..999)} #{STREETS.sample}",
          recipient_city_state_zip: "#{CITIES.sample} #{rand(10000..99999)}",
          recipient_tin: random_tin,
  
          payer_name_address: random_payer_name_address,
          payer_tin: random_tin,
  
          rents: money(0..5000),
          royalties: money(0..3000),
          other_income: money(5000..15000),
          federal_tax: money(0..3000)
        }
      end
  
      def self.money(range)
        format("%.2f", rand(range))
      end

      def self.random_tin
        "#{rand(100..999)}-#{rand(10..99)}-#{rand(1000..9999)}"
      end

      def self.random_payer_name_address
        "#{random_company_name}\n#{random_street_line}\n#{random_city_state} #{rand(10_000..99_999)}"
      end

      def self.random_company_name
        "#{titleize(random_word)} #{titleize(random_word)} #{%w[LLC Inc Corp Group].sample}"
      end

      def self.random_street_line
        "#{rand(100..9999)} #{titleize(random_word)} #{%w[St Ave Rd Blvd Ln Way Dr Ct Pl].sample}"
      end

      def self.random_city_state
        city = [titleize(random_word), titleize(random_word)].sample
        state = Array.new(2) { rand(65..90).chr }.join
        "#{city}, #{state}"
      end

      def self.random_word(min: 3, max: 8)
        length = rand(min..max)
        Array.new(length) { rand(97..122).chr }.join
      end

      def self.titleize(word)
        word[0].upcase + word[1..]
      end
    end
  end
  