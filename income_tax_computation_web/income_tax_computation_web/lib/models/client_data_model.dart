class ClientData {
  String name;
  String fatherName;
  String pan;
  String dob;
  String ay;
  String businessNature;

  double businessIncome;
  double otherIncome;
  double deduction80c;
  double tds;

  ClientData({
    this.name = '',
    this.fatherName = '',
    this.pan = '',
    this.dob = '',
    this.ay = '',
    this.businessNature = '',
    this.businessIncome = 0,
    this.otherIncome = 0,
    this.deduction80c = 0,
    this.tds = 0,
  });

  double get totalIncome => businessIncome + otherIncome;

  double get taxableIncome => totalIncome - deduction80c;

  double get incomeTax {
    double income = taxableIncome;

    if (income <= 250000) return 0;
    if (income <= 500000) return (income - 250000) * 0.05;
    if (income <= 1000000) {
      return 12500 + (income - 500000) * 0.2;
    }
    return 112500 + (income - 1000000) * 0.3;
  }

  double get rebate87a {
    if (taxableIncome <= 500000) {
      return incomeTax;
    }
    return 0;
  }

  double get finalTax {
    double tax = incomeTax - rebate87a;
    double cess = tax * 0.04;
    return tax + cess;
  }

  double get payableOrRefund {
    return finalTax - tds;
  }
}