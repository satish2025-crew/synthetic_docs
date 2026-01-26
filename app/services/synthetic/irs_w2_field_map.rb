module Synthetic
    module IrsW2FieldMap
      ALL = {
        employee_ssn: "topmostSubform[0].CopyA[0].EmployeeSSN[0]",
        employer_ein: "topmostSubform[0].CopyA[0].EmployerEIN[0]",
  
        employee_name: "topmostSubform[0].CopyA[0].EmployeeName[0]",
        employee_address: "topmostSubform[0].CopyA[0].EmployeeAddress[0]",
  
        employer_name: "topmostSubform[0].CopyA[0].EmployerName[0]",
        employer_address: "topmostSubform[0].CopyA[0].EmployerAddress[0]",
  
        wages: "topmostSubform[0].CopyA[0].Wages[0]",
        federal_withheld: "topmostSubform[0].CopyA[0].FederalTax[0]",
        social_security_wages: "topmostSubform[0].CopyA[0].SSWages[0]",
        medicare_wages: "topmostSubform[0].CopyA[0].MedicareWages[0]"
      }.freeze
    end
  end
  