module Synthetic
    class Irs1040FdfBuilder
      def self.build(fields)
        fdf = +"%FDF-1.2\n1 0 obj\n<< /FDF << /Fields [\n"
        fields.each { |k,v| fdf << "<< /T (#{esc(k)}) /V (#{esc(v)}) >>\n" }
        fdf << "] >> >>\nendobj\ntrailer\n<< /Root 1 0 R >>\n%%EOF"
        fdf
      end
  
      def self.esc(v)
        v.to_s.gsub(/[()\\]/) { |m| "\\#{m}" }
      end
    end
  end
  