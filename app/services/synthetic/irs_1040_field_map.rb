module Synthetic
    module Irs1040FieldMap
      PAGE1 = {
        # ---- Identity ----
        first_name: "topmostSubform[0].Page1[0].f1_01[0]",
        last_name:  "topmostSubform[0].Page1[0].f1_02[0]",
        middle:     "topmostSubform[0].Page1[0].f1_03[0]",
        ssn:        "topmostSubform[0].Page1[0].f1_16[0]",
  
        # ---- Address ----
        street: "topmostSubform[0].Page1[0].Address_ReadOrder[0].f1_20[0]",
        city:   "topmostSubform[0].Page1[0].Address_ReadOrder[0].f1_22[0]",
        state:  "topmostSubform[0].Page1[0].Address_ReadOrder[0].f1_23[0]",
        zip:    "topmostSubform[0].Page1[0].Address_ReadOrder[0].f1_24[0]",
  
        # ---- Filing Status ----
        filing_single: "topmostSubform[0].Page1[0].c1_1[0]",
        filing_mfj:    "topmostSubform[0].Page1[0].c1_2[0]",
        filing_hoh:    "topmostSubform[0].Page1[0].c1_4[0]",
  
        # ---- Income ----
        wages: "topmostSubform[0].Page1[0].f1_47[0]",
        interest: "topmostSubform[0].Page1[0].f1_48[0]",
        dividends: "topmostSubform[0].Page1[0].f1_49[0]",
        capital_gains: "topmostSubform[0].Page1[0].f1_52[0]",
        other_income:  "topmostSubform[0].Page1[0].f1_54[0]",
        total_income: "topmostSubform[0].Page1[0].f1_55[0]"
      }.freeze
  
      # ---- Dependents (EXPLICIT, CORRECT) ----
      DEPENDENTS = {
        dep1_name: "topmostSubform[0].Page1[0].Table_Dependents[0].Row1[0].f1_31[0]",
        dep1_rel:  "topmostSubform[0].Page1[0].Table_Dependents[0].Row1[0].f1_32[0]",
        dep1_ssn:  "topmostSubform[0].Page1[0].Table_Dependents[0].Row1[0].f1_33[0]",
  
        dep2_name: "topmostSubform[0].Page1[0].Table_Dependents[0].Row2[0].f1_35[0]",
        dep2_rel:  "topmostSubform[0].Page1[0].Table_Dependents[0].Row2[0].f1_36[0]",
        dep2_ssn:  "topmostSubform[0].Page1[0].Table_Dependents[0].Row2[0].f1_37[0]",
  
        dep3_name: "topmostSubform[0].Page1[0].Table_Dependents[0].Row3[0].f1_39[0]",
        dep3_rel:  "topmostSubform[0].Page1[0].Table_Dependents[0].Row3[0].f1_40[0]",
        dep3_ssn:  "topmostSubform[0].Page1[0].Table_Dependents[0].Row3[0].f1_41[0]",
  
        dep4_name: "topmostSubform[0].Page1[0].Table_Dependents[0].Row4[0].f1_43[0]",
        dep4_rel:  "topmostSubform[0].Page1[0].Table_Dependents[0].Row4[0].f1_44[0]",
        dep4_ssn:  "topmostSubform[0].Page1[0].Table_Dependents[0].Row4[0].f1_45[0]"
      }.freeze
  
      PAGE2 = {
        agi: "topmostSubform[0].Page2[0].f2_01[0]",
        std_ded: "topmostSubform[0].Page2[0].f2_23[0]",
        taxable: "topmostSubform[0].Page2[0].f2_24[0]",
        tax: "topmostSubform[0].Page2[0].f2_35[0]",
        withheld: "topmostSubform[0].Page2[0].f2_28[0]",
        refund: "topmostSubform[0].Page2[0].f2_34[0]",
        owed: "topmostSubform[0].Page2[0].f2_37[0]"
      }.freeze
  
      ALL = PAGE1.merge(DEPENDENTS).merge(PAGE2).freeze
    end
  end
  