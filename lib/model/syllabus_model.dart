import 'dart:convert';

SyllabusModel syllabusModelFromJson(String str) => SyllabusModel.fromJson(json.decode(str));

String syllabusModelToJson(SyllabusModel data) => json.encode(data.toJson());

class SyllabusModel {
    SyllabusModel({
        required this.classId,
        required this.className,
        required this.sectionId,
        required this.sectionName,
        required this.schoolId,
        required this.sessionId,
        required this.syllabuses,
        required this.subjects,
    });

    int classId;
    String className;
    int sectionId;
    String sectionName;
    dynamic schoolId;
    dynamic sessionId;
    List<Syllabuse> syllabuses;
    List<Subject> subjects;

    factory SyllabusModel.fromJson(Map<String, dynamic> json) => SyllabusModel(
        classId: json["class_id"],
        className: json["class_name"],
        sectionId: json["section_id"],
        sectionName: json["section_name"],
        schoolId: json["school_id"],
        sessionId: json["session_id"],
        syllabuses: List<Syllabuse>.from(json["syllabuses"].map((x) => Syllabuse.fromJson(x))),
        subjects: List<Subject>.from(json["subjects"].map((x) => Subject.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "class_id": classId,
        "class_name": className,
        "section_id": sectionId,
        "section_name": sectionName,
        "school_id": schoolId,
        "session_id": sessionId,
        "syllabuses": List<dynamic>.from(syllabuses.map((x) => x.toJson())),
        "subjects": List<dynamic>.from(subjects.map((x) => x.toJson())),
    };
}

class Syllabuse {
    Syllabuse({
        required this.id,
        required this.title,
        required this.subjectId,
        required this.subjectName,
        required this.file,
        required this.fileUrl,
    });

    int id;
    String title;
    dynamic subjectId;
    String subjectName;
    String file;
    String fileUrl;

    factory Syllabuse.fromJson(Map<String, dynamic> json) => Syllabuse(
        id: json["id"],
        title: json["title"],
        subjectId: json["subject_id"],
        subjectName: json["subject_name"],
        file: json["file"],
        fileUrl: json["file_url"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "subject_id": subjectId,
        "subject_name": subjectName,
        "file": file,
        "file_url": fileUrl,
    };
}

class Subject {

  Subject({
    required this.subjectId, 
    required this.subjectName
  });

  int subjectId;
  String subjectName;

  factory Subject.fromJson(Map<String, dynamic> json) => Subject(
    subjectId: json["id"],
    subjectName: json["name"],
  );

  Map<String, dynamic> toJson() => {
    "subject_id": subjectId,
    "subject_name": subjectName,
  };
}
