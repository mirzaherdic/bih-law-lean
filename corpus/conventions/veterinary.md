# Norm conventions: veterinary matters, animal welfare and plant protection

Part of the `norms.jsonl` conventions of `corpus/README.md` ("Conventions (MH-56)"). Read it, after the README, to extract norms
from acts of this kind; notes on single acts are in `corpus/notes/` (index: `corpus/conventions-and-notes.md`).

- Veterinary laws (MH-1634, the FBiH Zakon o veterinarstvu 46/00) use these addressees, with the act's own term in parentheses:
  `animal keeper` (držalac životinje), `dog keeper`, `user of the facility` (whoever runs a farm, slaughterhouse, feed or rendering facility),
  `holder of carcasses, confiscated products or by-products`, `consignor`, `consignee`, `carrier`, `importer`, `exporter`,
  `veterinary organisation` (station, clinic and pharmacy together), `veterinary station`, `veterinary clinic`, `veterinary pharmacy`,
  `veterinary institution`, `veterinary service of a legal person`, `independent veterinary practice` (as an organisation) and `veterinarian in
  independent practice` (duties of the person), `veterinarian`, `veterinary worker`, `Veterinary Chamber`, `Veterinary Institute of the Federation`,
  `Veterinary Faculty`, `Federal Minister`, `Federal Ministry`, `cantonal minister`, `cantonal ministry`, `federal` / `federal border` /
  `cantonal` / `municipal veterinary inspector`, `competent veterinary inspector` (whichever is competent). A passive duty of a facility or an
  animal is addressed to whoever runs or keeps it.
- Value keys besides deadlines and fines (MH-1634): `diameter_km_min` (an infected area), `distance_km_min` (from the focus of infection),
  `threshold_livestock_units_min_exclusive`, `threshold_poultry_rabbit_livestock_units_min_exclusive`, `weight_kg_max`, `permit_years`,
  `deadline_hours_before` (`deadline_from` begins with "before"), `work_experience_years_min`, `absence_working_days_min_exclusive`,
  `imprisonment_months_min_exclusive`, `measure_years`, `measure_years_max`, `period_days_max`, `in_force_days`.
- Lists (MH-1634): tasks, powers and offences one norm per item; a list of measures of which "one or more" may be ordered, of grounds, of
  conditions, of aims or of contents is one norm that names every item by its number, with a `covered` record. Regulations a minister
  "propisuje" are `competence`. "Ima pravo i obavezu" of an inspector is `obligation`.
- Laws on veterinary medicines (MH-1657, the FBiH law 15/98, 70/08) add the addressees `manufacturer` (proizvođač), `applicant` (podnosilac zahtjeva), `Commission for
  Veterinary Medicines`, `legal person testing medicines`, `legal person carrying out regular and special control`, `legal person determined by the Ministry`, `State
  Veterinary Office` and `whoever places the medicine on the market` (a passive duty that names nobody). "May be placed on the market only if" is a `prohibition`. Value keys:
  `permit_years_max`, `retention_years` (counted from `deadline_from`), `deadline_months_before`, `term_years`, `copies`.
- Animal welfare laws (MH-1661, the state law 25/09, 9/18) add `keeper of a pet`, `keeper of a dog or cat`, `pet shop`, `slaughterhouse`, `owner of an animal
  shelter`, `hygiene service`, `user of a hunting ground`, `keeper of animals in a zoo or at an exhibition`, `legal person carrying out animal experiments`,
  `official veterinarian`, `Ethics Commission`, `Expert Council`. "Smatra se mučenjem životinja" is a `definition`. Value keys: `age_days_max_exclusive`,
  `age_weeks_max_exclusive`, `age_years_max_exclusive`, `period_hours_after_birth`, `applies_from_year`.
- Plant protection products laws (MH-1661, the state law 49/04) write "plant protection products" for "fitofarmaceutska sredstva (FFS)" and use `trader in plant
  protection products`, `user of plant protection products`, `applicant for registration`, `registration holder`, `Commission for plant protection products`,
  `Administration of BiH for Plant Health Protection`, `competent authorities of the entities and Brčko District`, `provider of a public service`,
  `certification body`, `equipment holder`, `agricultural` / `phytosanitary` / `sanitary inspector`. "Na prijedlog Uprave" is a condition of the Council of Ministers'
  power. Value keys: `registration_years_max`, `extension_years_max`, `permit_years_max`, `permit_days_max`, `deadline_months_before_min`,
  `retention_years_min`, `deadline_date_each_year`. A mandatory fine ("mandatna kazna") is `fine_km`, with a condition saying it is collected on the spot.
- The state Zakon o veterinarstvu u BiH 34/02 (MH-1663) adds these addressees: `State Veterinary Office` (Ured), `Council of Ministers`,
  `Ministry of Foreign Trade and Economic Relations`, `competent authority of the entity or Brčko District`, `national veterinary institute (NVI)`,
  `State Veterinary Council`, `Users' Council`, `Operational Agency`, `veterinary and hygiene service`, `official veterinarian`, `authorised veterinarian`,
  `border veterinary inspector`, `concession holder`. `animal keeper` is its "imalac životinje", `guardian` its "čuvar". "Ima pravo i dužnost" of an
  inspector is `obligation`. An offence is a `prohibition` whose `refs` are the provision in brackets as printed; an on-the-spot fine is a `fine_km`
  with the condition of MH-1661. Further value keys: `members_min`, `detention_hours_max`, `training_years`, `adult_animals_max`, `exhibition_days_per_year_min`,
  `period_months` and `period_years` (how often a report is due), `count_per_year_min`.
