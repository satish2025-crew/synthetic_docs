module Synthetic
    module Irs1099FieldMap
      ALL = {
        payer_name: "topmostSubform[0].CopyA[0].PayerName[0]",
        payer_tin: "topmostSubform[0].CopyA[0].PayerTIN[0]",
        recipient_name: "topmostSubform[0].CopyA[0].RecipientName[0]",
        recipient_tin: "topmostSubform[0].CopyA[0].RecipientTIN[0]",
        nonemployee_comp: "topmostSubform[0].CopyA[0].NonemployeeComp[0]"
      }.freeze
    end
  end
  