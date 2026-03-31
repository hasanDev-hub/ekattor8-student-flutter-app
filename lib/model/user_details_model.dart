import 'dart:convert';

UserDetailsModel userDetailsModelFromJson(String str) => UserDetailsModel.fromJson(json.decode(str));

String userDetailsModelToJson(UserDetailsModel data) => json.encode(data.toJson());

class UserDetailsModel {
    UserDetailsModel({
        this.userId,
        this.classId,
        this.sectionId,
        this.schoolId,
        this.schoolName,
        this.code,
        this.parentName,
        this.name,
        this.email,
        this.role,
        this.address,
        this.phone,
        this.birthday,
        this.gender,
        this.bloodGroup,
        this.photo,
        this.runningSession,
        this.className,
        this.sectionName,
    });

    int ? userId;
    dynamic code;
    String ? name;
    String ? email;
    String ? className;
    String ? role;
    int ? classId;
    String ? sectionName;
    int ? sectionId;
    dynamic schoolId;
    String ?  schoolName;
    dynamic runningSession;
    String ? parentName;
    String ? address;
    String ? phone;
    int ? birthday;
    String ? gender;
    String ? bloodGroup;
    String ? photo;

    factory UserDetailsModel.fromJson(Map<String, dynamic> json) => UserDetailsModel(
        userId: json["user_id"],
        classId: json["class_id"],
        sectionId: json["section_id"],
        schoolId: json["school_id"],
        schoolName: json["school_name"],
        code: json["code"],
        parentName: json["parent_name"],
        name: json["name"],
        email: json["email"],
        role: json["role"],
        address: json["address"],
        phone: json["phone"],
        birthday: json["birthday"],
        gender: json["gender"],
        bloodGroup: json["blood_group"],
        photo: json["photo"],
        runningSession: json["running_session"],
        className: json["class_name"],
        sectionName: json["section_name"],
    );

    Map<String, dynamic> toJson() => {
        "user_id": userId,
        "class_id": classId,
        "section_id": sectionId,
        "school_id": schoolId,
        "school_name": schoolName,
        "code": code,
        "parent_name": parentName,
        "name": name,
        "email": email,
        "role": role,
        "address": address,
        "phone": phone,
        "birthday": birthday,
        "gender": gender,
        "blood_group": bloodGroup,
        "photo": photo,
        "running_session": runningSession,
        "class_name": className,
        "section_name": sectionName,
    };
}
