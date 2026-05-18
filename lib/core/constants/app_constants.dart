import '../../data/models/college.dart';

abstract final class AppConstants {
  static const String appName = 'CampusFlow';
  static const String allowedEmailDomain = '@jihc.edu.kz';
  static const String supportedCollegeName = 'Jambyl Innovation High College';
  static const String comingSoonMessage =
      'CampusFlow support for this college is coming soon.';

  static const List<String> certificateTypes = <String>[
    'Enrollment Certificate',
    'Student Status Certificate',
    'Academic Transcript Request',
    'Tuition Statement',
    'Military Registration Letter',
    'Scholarship Confirmation',
  ];

  static List<College> defaultColleges = <College>[
    College(
      id: 'parasat-college',
      name: 'Parasat College',
      logo: 'PC',
      isAvailable: false,
    ),
    College(
      id: 'bolashaq-college',
      name: 'Bolashaq College',
      logo: 'BC',
      isAvailable: false,
    ),
    College(
      id: 'almaty-polytechnic-college',
      name: 'Almaty Polytechnic College',
      logo: 'AP',
      isAvailable: false,
    ),
    College(
      id: 'kazakhstan-international-linguistic-college',
      name: 'Kazakhstan International Linguistic College',
      logo: 'KL',
      isAvailable: false,
    ),
    College(
      id: 'urban-college',
      name: 'Urban College',
      logo: 'UC',
      isAvailable: false,
    ),
    College(
      id: 'innovative-college',
      name: 'Innovative College',
      logo: 'IC',
      isAvailable: false,
    ),
    College(
      id: 'zhansugurov-college',
      name: 'Zhansugurov College',
      logo: 'ZC',
      isAvailable: false,
    ),
    College(
      id: 'jambyl-innovation-high-college',
      name: supportedCollegeName,
      logo: 'JI',
      isAvailable: true,
    ),
  ];
}
