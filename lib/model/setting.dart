class Setting {
  final bool lockEnable;
  final String? pin;
  final String? securityQuestion;
  final String? securityAnswer;

  Setting({
    this.lockEnable = false,
    this.pin,
    this.securityQuestion,
    this.securityAnswer,
  });
}
