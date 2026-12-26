import 'dart:ui' show Locale;

import 'package:lotti/features/demo/seed/earth_tour/l10n/earth_tour_cs.dart';
import 'package:lotti/features/demo/seed/earth_tour/l10n/earth_tour_da.dart';
import 'package:lotti/features/demo/seed/earth_tour/l10n/earth_tour_de.dart';
import 'package:lotti/features/demo/seed/earth_tour/l10n/earth_tour_en.dart';
import 'package:lotti/features/demo/seed/earth_tour/l10n/earth_tour_es.dart';
import 'package:lotti/features/demo/seed/earth_tour/l10n/earth_tour_fr.dart';
import 'package:lotti/features/demo/seed/earth_tour/l10n/earth_tour_it.dart';
import 'package:lotti/features/demo/seed/earth_tour/l10n/earth_tour_nl.dart';
import 'package:lotti/features/demo/seed/earth_tour/l10n/earth_tour_pt.dart';
import 'package:lotti/features/demo/seed/earth_tour/l10n/earth_tour_ro.dart';
import 'package:lotti/features/demo/seed/earth_tour/l10n/earth_tour_sv.dart';

/// Every word of the Earth tour in one language, by the keys of
/// `earth_tour_plan.dart`. A journey told in paragraphs is keyed by event, not
/// by its English text as the older seed catalogs are.
typedef EarthTourText = ({
  /// The names of the two categories.
  String mission,
  String science,

  /// Name and one line on each traveller.
  Map<String, (String name, String about)> people,
  Map<String, (String title, String about)> projects,
  Map<String, (String title, String text, List<String> photos)> events,
  Map<String, (String title, String text, List<String> steps)> tasks,

  /// The planner's summary of a day, by how many days ago it was.
  Map<int, String> days,
});

/// The tour in every language the demo world speaks.
const earthTourTexts = <String, EarthTourText>{
  'en': earthTourEn,
  'de': earthTourDe,
  'fr': earthTourFr,
  'it': earthTourIt,
  'es': earthTourEs,
  'cs': earthTourCs,
  'nl': earthTourNl,
  'ro': earthTourRo,
  'pt': earthTourPt,
  'da': earthTourDa,
  'sv': earthTourSv,
};

/// The tour in the language of [locale], or in English without one.
EarthTourText earthTourTextFor(Locale locale) =>
    earthTourTexts[locale.languageCode] ?? earthTourEn;
