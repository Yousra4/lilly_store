import 'package:flutter/material.dart';
class ValidatorProvider extends ChangeNotifier {
  bool branchValidator = false;
  changingBranchValidator(bool val) {
    branchValidator = val;
    notifyListeners();
  }

  bool searchValidator = false;
  changingSearchValidator(bool val) {
    searchValidator = val;
    notifyListeners();
  }

  bool teamValidator = false;
  changingTeamValidator(bool val) {
    teamValidator = val;
    notifyListeners();
  }

  bool shiftValidator = false;
  changingShiftValidator(bool val) {
    shiftValidator = val;
    notifyListeners();
  }

  bool roleValidator = false;
  changingRoleValidator(bool val) {
    roleValidator = val;
    notifyListeners();
  }

  bool sizeValidator = false;
  changingSizeValidator(bool val) {
    sizeValidator = val;
    notifyListeners();
  }

  bool moduleValidator = false;
  changingModuleValidator(bool val) {
    moduleValidator = val;
    notifyListeners();
  }

  bool logoValidator = false;
  changingLogoValidator(bool val) {
    logoValidator = val;
    notifyListeners();
  }

  bool startTimeValidator = false;
  changingStartTimeValidator(bool val) {
    startTimeValidator = val;
    notifyListeners();
  }

  bool endTimeValidator = false;
  changingEndTimeValidator(bool val) {
    endTimeValidator = val;
    notifyListeners();
  }

  bool daysValidator = false;
  changingDaysValidator(bool val) {
    daysValidator = val;
    notifyListeners();
  }

  bool locationRangeValidator = false;
  changingLocationRangeValidator(bool val) {
    locationRangeValidator = val;
    notifyListeners();
  }

  bool requestTypeValidator = false;
  changingRequestTypeValidator(bool val) {
    requestTypeValidator = val;
    notifyListeners();
  }

  bool startDateValidator = false;
  changingStartDateValidator(bool val) {
    startDateValidator = val;
    notifyListeners();
  }

  bool endDateValidator = false;
  changingEndDateValidator(bool val) {
    endDateValidator = val;
    notifyListeners();
  }

  bool requestReasonValidator = false;
  changingRequestReasonValidator(bool val) {
    requestReasonValidator = val;
    notifyListeners();
  }


  leaveForm(){
    branchValidator = false;
    teamValidator = false;
    shiftValidator = false;
    roleValidator = false;
    sizeValidator = false;
    moduleValidator = false;
    logoValidator = false;
    startTimeValidator = false;
    endTimeValidator = false;
    daysValidator = false;
    locationRangeValidator = false;
  }

}
