import '../model/setting.dart';

class SecurityService {
  Setting _setting = Setting(lockEnable: false);

  Setting get setting => _setting;
  bool get isLocked => _setting.lockEnable;

  void setPin(String pin) {
    _setting = Setting(
      lockEnable: true,
      pin: pin,
      securityQuestion: _setting.securityQuestion,
      securityAnswer: _setting.securityAnswer,
    );
  }

  bool verifyPin(String pin) => _setting.lockEnable && _setting.pin == pin;

  void setSecurityQuestion(String question, String answer) {
    _setting = Setting(
      lockEnable: _setting.lockEnable,
      pin: _setting.pin,
      securityQuestion: question,
      securityAnswer: answer,
    );
  }

  bool verifySecurityAnswer(String answer) =>
      _setting.securityAnswer != null &&
      _setting.securityAnswer!.trim().toLowerCase() ==
          answer.trim().toLowerCase();

  void disableLock() {
    _setting = Setting(lockEnable: false);
  }
}
