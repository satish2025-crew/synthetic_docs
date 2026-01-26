module Synthetic
    class Irs1040DataGenerator
      FIRST_NAMES = %w[
        John Michael David Christopher Daniel
        Sarah Emily Jessica Amanda Jennifer
        Alex Ryan Kevin Brian Jason
        Priya Ananya Rohan Arjun Neha
      ].freeze
  
      LAST_NAMES = %w[
        Smith Johnson Brown Williams Miller
        Patel Shah Iyer Gupta Mehta
        Lee Kim Park Chen Wang
      ].freeze
  
      CITIES = [
        ["Raleigh", "NC", "27601"],
        ["Austin", "TX", "78701"],
        ["San Jose", "CA", "95112"],
        ["Seattle", "WA", "98101"],
        ["Atlanta", "GA", "30301"],
        ["Chicago", "IL", "60601"]
      ].freeze
  
      STREETS = %w[
        Oak Maple Pine Cedar Walnut Elm
        Main Park Hill Lake Sunset Ridge
      ].freeze
  
      def self.generate
        filing = %i[filing_single filing_mfj filing_hoh].sample
  
        wages = rand(40_000..160_000)
        interest = rand < 0.5 ? rand(50..2_000) : nil
        dividends = rand < 0.4 ? rand(100..3_000) : nil
        capital_gains = rand < 0.3 ? rand(500..15_000) : nil
        other_income = rand < 0.2 ? rand(200..5_000) : nil
  
        income_parts = [wages, interest, dividends, capital_gains, other_income].compact
        total_income = income_parts.sum
  
        std_ded = filing == :filing_mfj ? 27_700 : 13_850
        taxable = [total_income - std_ded, 0].max
        tax = (taxable * rand(0.1..0.18)).round
  
        withheld = rand < 0.7 ? rand((tax * 0.7)..(tax * 1.3)) : rand(0..(tax * 0.5))
        refund = withheld > tax ? withheld - tax : nil
        owed   = withheld < tax ? tax - withheld : nil
  
        first = FIRST_NAMES.sample
        last  = LAST_NAMES.sample
        city, state, zip = CITIES.sample
  
        data = {
          first_name: first,
          last_name: last,
          middle: ("A".."Z").to_a.sample,
          ssn: fake_ssn,
  
          street: "#{rand(100..9999)} #{STREETS.sample} St",
          city: city,
          state: state,
          zip: zip,
  
          filing => "1",
  
          wages: wages.to_s,
          interest: interest&.to_s,
          dividends: dividends&.to_s,
          capital_gains: capital_gains&.to_s,
          other_income: other_income&.to_s,
          total_income: total_income.to_s,
  
          agi: total_income.to_s,
          std_ded: std_ded.to_s,
          taxable: taxable.to_s,
          tax: tax.to_s,
          withheld: withheld.to_s,
          refund: refund&.to_s,
          owed: owed&.to_s
        }
  
        dependents = rand(0..4)
        dependents.times do |i|
          idx = i + 1
          data[:"dep#{idx}_name"] = "#{FIRST_NAMES.sample} #{last}"
          data[:"dep#{idx}_rel"]  = %w[Son Daughter Child Other].sample
          data[:"dep#{idx}_ssn"]  = fake_ssn
        end
  
        data.compact
      end
  
      def self.fake_ssn
        "9#{rand(100_000_000..999_999_999)}"
      end
    end
  end
  