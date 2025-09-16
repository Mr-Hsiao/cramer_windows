/// Member card sale logs data model
class MemberCardSaleLogsData {
  String? address;
  String? beginDate;
  String? birthday;
  String? cardNo;
  String? cardSn;
  String? certNo;
  String? certType;
  String? endDate;
  String? ethnicGroup;
  String? firstName;
  String? gender;
  String? lastName;
  String? listId;
  String? memberNo;
  String? nationality;
  String? phone;
  String? photo;
  String? remark;

  MemberCardSaleLogsData({
    this.address,
    this.beginDate,
    this.birthday,
    this.cardNo,
    this.cardSn,
    this.certNo,
    this.certType,
    this.endDate,
    this.ethnicGroup,
    this.firstName,
    this.gender,
    this.lastName,
    this.listId,
    this.memberNo,
    this.nationality,
    this.phone,
    this.photo,
    this.remark,
  });

  /// Create from JSON map
  factory MemberCardSaleLogsData.fromJson(Map<String, dynamic> json) {
    return MemberCardSaleLogsData(
      address: json['address'] as String?,
      beginDate: json['beginDate'] as String?,
      birthday: json['birthday'] as String?,
      cardNo: json['cardNo'] as String?,
      cardSn: json['cardSn'] as String?,
      certNo: json['certNo'] as String?,
      certType: json['certType'] as String?,
      endDate: json['endDate'] as String?,
      ethnicGroup: json['ethnicGroup'] as String?,
      firstName: json['firstName'] as String?,
      gender: json['gender'] as String?,
      lastName: json['lastName'] as String?,
      listId: json['listId'] as String?,
      memberNo: json['memberNo'] as String?,
      nationality: json['nationality'] as String?,
      phone: json['phone'] as String?,
      photo: json['photo'] as String?,
      remark: json['remark'] as String?,
    );
  }

  /// Convert to JSON map
  Map<String, dynamic> toJson() {
    return {
      'address': address,
      'beginDate': beginDate,
      'birthday': birthday,
      'cardNo': cardNo,
      'cardSn': cardSn,
      'certNo': certNo,
      'certType': certType,
      'endDate': endDate,
      'ethnicGroup': ethnicGroup,
      'firstName': firstName,
      'gender': gender,
      'lastName': lastName,
      'listId': listId,
      'memberNo': memberNo,
      'nationality': nationality,
      'phone': phone,
      'photo': photo,
      'remark': remark,
    };
  }
}