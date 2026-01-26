module Synthetic
    class IrsW2DataGenerator
      FIRST_NAMES = %w[John Michael David Alex Ryan Chris Daniel Robert Kevin]
      LAST_NAMES  = %w[Smith Johnson Brown Miller Garcia Patel Nguyen Kim]
      STATES      = %w[CA TX NY FL IL WA NC GA AZ]
  
      def self.generate
        wages = rand(45_000..145_000)
  
        {
          employee_first: FIRST_NAMES.sample,
          employee_last:  LAST_NAMES.sample,
          employee_middle: ("A".."Z").to_a.sample,
          employee_ssn: format("%03d-%02d-%04d", rand(100..999), rand(10..99), rand(1000..9999)),
          employee_address: "#{rand(100..999)} Main St, #{STATES.sample}",
  
          employer_name: "#{LAST_NAMES.sample} Technologies Inc",
          employer_ein:  format("%02d-%07d", rand(10..99), rand(1_000_000..9_999_999)),
          employer_address: "#{rand(100..999)} Corporate Blvd",
  
          wages: format("%.2f", wages),
          federal_tax: format("%.2f", wages * rand(0.10..0.22)),
          ss_wages: format("%.2f", wages),
          ss_tax: format("%.2f", wages * 0.062),
          medicare_wages: format("%.2f", wages),
          medicare_tax: format("%.2f", wages * 0.0145),
  
          state: STATES.sample,
          state_ein: rand(10_000_000..99_999_999).to_s,
          state_wages: format("%.2f", wages * rand(0.8..1.0)),
          state_tax: format("%.2f", wages * rand(0.02..0.07))
        }
      end
    end
  end
  