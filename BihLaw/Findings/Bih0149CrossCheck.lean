import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0149, cross-check (MH-431)

Second formalization, written without reading `BihLaw.Findings.Bih0149` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/rs/zakon-o-obaveznom-zdravstvenom-osiguranju/`,
`corpus/rs/pravilnik-o-postupku-ostvarivanja-prava-na-zdravstvenu-zastitu-u-republici-srpskoj/` and
`corpus/rs/zakon-o-zdravstvenoj-zastiti/`.

**The law.** Zakon o obaveznom zdravstvenom osiguranju (Službeni glasnik Republike Srpske 93/22,
132/22, 67/26; čl. 32 and čl. 35 were replaced whole by 67/26 čl. 12 and 13, in force on the eighth
day after 21 July 2026; the corpus applies the amendments):

* čl. 28 st. 2: the right to health care at the expense of compulsory insurance "ostvaruje se u
  zdravstvenoj ustanovi u Republici sa kojom Fond ima zaključen ugovor, pod uslovom da su uplaćene
  sve dospjele obaveze po osnovu doprinosa"; st. 3: the Minister adopts the Pravilnik o postupku
  ostvarivanja prava na zdravstvenu zaštitu.
* čl. 29 st. 1: "Osigurano lice pristup primarnom nivou zdravstvene zaštite ostvaruje u zdravstvenoj
  ustanovi preko tima porodične medicine, pedijatrijskog tima i ginekološkog tima kod koga je
  registrovano": the "tim u kom je registrovan" is one of these three teams.
* čl. 32 st. 1: "Osigurano lice pristup specijalističko-konsultativnoj zdravstvenoj zaštiti ostvaruje
  na prijedlog tima u kom je registrovan u zdravstvenoj ustanovi na primarnom nivou zdravstvene
  zaštite."; st. 2: in a public secondary or tertiary institution in the Republic with a contract.
* čl. 35 st. 1: "Osigurano lice pristup bolničkoj zdravstvenoj zaštiti ostvaruje u zdravstvenoj
  ustanovi na sekundarnom i tercijarnom nivou zdravstvene zaštite u Republici sa kojom je Fond
  zaključio ugovor u skladu sa ovim zakonom na prijedlog tima u kom je registrovan u zdravstvenoj
  ustanovi na primarnom nivou zdravstvene zaštite ili ukoliko je upućivanje na bolničko liječenje
  neodložno potrebno na prijedlog doktora medicine iz službe hitne medicinske pomoći ili prijedlog
  doktora medicine specijaliste iz specijalističko-konsultativne zdravstvene zaštite."
* čl. 71 tač. 7: insured persons are not provided "korišćenje zdravstvene zaštite u suprotnosti sa
  načinom i uslovima za ostvarivanje prava na zdravstvenu zaštitu koji je propisan ovim zakonom i
  propisima kojima je uređena oblast zdravstvene zaštite": care reached another way is not care at
  the insurance's expense. Read with it, čl. 32 st. 1 and čl. 35 st. 1 are duties on how insured
  access is had.

**The bylaw.** Правилник о поступку остваривања права на здравствену заштиту у Републици Српској
(Službeni glasnik Republike Srpske 53/25, 105/26), adopted under ZZO čl. 28 st. 3; in force on the
eighth day after 24 June 2025; 105/26 did not touch čl. 19:

* čl. 2: the right "на терет средстава обавезног здравственог осигурања … остварује се у здравственој
  установи у Републици са којом Фонд … има закључен уговор …, под условом да су уплаћене све доспјеле
  обавезе по основу доприноса": the whole rulebook is about insured care.
* čl. 4 st. 1, 2, 5: registration with the family-medicine doctor, the paediatrician or the
  gynaecologist (the three teams of ZZO čl. 29 st. 1).
* čl. 19 st. 1: hospital treatment on the referral of the chosen doctor; st. 2: if urgently needed,
  of the emergency doctor or the specialist of specialist-consultative care (as ZZO čl. 35 st. 1).
* čl. 19 st. 3: "Доктор медицине специјалиста психијатрије/неуропсихијатрије, доктор медицине
  специјалиста физикалне медицине и рехабилитације и доктор стоматологије запослен у здравственој
  установи на примарном нивоу здравствене заштите са којом Фонд има закључен уговор може осигурано
  лице упутити, односно издати упутницу за здравствену установу секундарног или терцијарног нивоа
  здравствене заштите са којом Фонд има закључен уговор."

**The collision.** An insured person, contributions paid, registered with a family-medicine team. A
psychiatrist employed at a primary-level institution with a Fund contract (not a member of that
team) refers the person, not urgently, to a contracted secondary-level hospital in the Republic for
hospital treatment. Pravilnik čl. 19 st. 3 allows insured access on that referral; ZZO čl. 35 st. 1
(with čl. 71 tač. 7) gives insured access to hospital care only on the registered team's proposal, or
in urgent cases the emergency doctor's or the consultant specialist's. A bylaw against its law,
neither yielding: genuine (`conflict`); the law is applied (`law_prevails`). The same holds for
specialist-consultative care and čl. 32 st. 1 (`conflict_consultative`).

**Readings.**

* "упутити, односно издати упутницу" in čl. 19 st. 3 makes the specialist's referral the basis of
  insured access, as the chosen doctor's referral is in st. 1 ("упућује на основу упутнице") and the
  urgent referrals are in st. 2: st. 3 adds referrers to the list of st. 1–2, inside a rulebook that
  governs only insured care (čl. 2). The conduct type is therefore "whose referral the access rests
  on".
* ZZO čl. 35 st. 1 and čl. 32 st. 1 are read as exhaustive: they name the proposer and, for hospital
  care, the urgent alternatives; where the law lets others propose it names them (čl. 31 st. 1 the
  registered dentist for diagnostics, čl. 34 st. 1 the registered dentist for dental care, čl. 35
  st. 4 the treating doctor for an escort).
* Dental care is outside the situation type, for both norms alike: ZZO čl. 34 st. 1 lets "doktor
  stomatologije … kod kojeg je registrovan" propose access to dental care at every level, so for a
  dentist's dental referral the bylaw may agree with the law. The witness uses the psychiatrist.
* Zakon o zdravstvenoj zaštiti (57/22, 62/25, 59/26) čl. 151 st. 3 says the same as the bylaw: such
  specialists and dentists "zaposlen u zdravstvenoj ustanovi na primarnom nivou zdravstvene zaštite,
  može uputiti pacijenta na sekundarni ili tercijarni nivo zdravstvene zaštite". It is a rule of the
  referral system, not of access at the insurance's expense, which ZZO čl. 35 st. 1 governs (ZZO
  čl. 12 applies the health-care law only "na pitanja koja nisu uređena ovim zakonom"); ZZO čl. 35 is
  also the later text (67/26) and the special one for insured care. It is not formalized here; it
  does not make the bylaw's permission a permission of ZZO.
* No `yields`/`overrides`: ZZO čl. 28 st. 3 delegates "postupak", which is no clause that the law
  gives way to the rulebook; the rulebook has no clause on the law.
* Not formalized: čl. 32 st. 2–3 (public or, by Fund decision, private institutions for consultative
  care); the witness is a public institution, so they only narrow both alike.
-/

namespace BihLaw.Findings.Bih0149CrossCheck

open BihLaw

/-- Whose referral (proposal) the insured access rests on. -/
inductive Referrer where
  /-- the family-medicine, paediatric or gynaecological team the person is registered with (ZZO
  čl. 29 st. 1, čl. 32 st. 1, čl. 35 st. 1) -/
  | registeredTeam
  /-- a doctor of the emergency medical service (čl. 35 st. 1) -/
  | emergencyDoctor
  /-- a specialist of specialist-consultative care (čl. 35 st. 1) -/
  | consultantSpecialist
  /-- a specialist in psychiatry/neuropsychiatry at primary level, not of the registered team -/
  | primaryPsychiatrist
  /-- a specialist in physical medicine and rehabilitation at primary level -/
  | primaryPhysiatrist
  /-- a dentist at primary level -/
  | primaryDentist
  deriving Repr, DecidableEq

/-- The care the referral is for (dental care, ZZO čl. 34, is outside this type). -/
inductive Care where
  | hospital
  | consultative
  deriving Repr, DecidableEq

/-- One insured person's referral to a secondary or tertiary institution. -/
structure Situation where
  /-- the person is an insured person (osigurano lice, ZZO čl. 14 st. 2) -/
  insured : Bool
  /-- all contributions due are paid (ZZO čl. 28 st. 2; Pravilnik čl. 2) -/
  contributionsPaid : Bool
  care : Care
  /-- the institution referred to is at secondary or tertiary level -/
  targetSecondaryOrTertiary : Bool
  /-- the institution referred to is in the Republic -/
  targetInRepublic : Bool
  /-- the Fund has a contract with the institution referred to -/
  targetContracted : Bool
  /-- the primary-level specialist or dentist is employed at a primary-level institution with a Fund
  contract (Pravilnik čl. 19 st. 3) -/
  referrerAtContractedPrimary : Bool
  /-- the referral to hospital treatment is urgently needed ("neodložno potrebno", čl. 35 st. 1) -/
  urgent : Bool
  deriving Repr, DecidableEq

def zzoSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o obaveznom zdravstvenom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 93/22, 132/22, 67/26", article }

def pravSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о поступку остваривања права на здравствену заштиту у Републици Српској",
    gazette := "Službeni glasnik Republike Srpske 53/25, 105/26", article }

/-- The proposers ZZO lets insured access rest on: for hospital care "na prijedlog tima u kom je
registrovan … ili ukoliko je upućivanje na bolničko liječenje neodložno potrebno na prijedlog doktora
medicine iz službe hitne medicinske pomoći ili prijedlog doktora medicine specijaliste iz
specijalističko-konsultativne zdravstvene zaštite" (čl. 35 st. 1); for consultative care "na prijedlog
tima u kom je registrovan" (čl. 32 st. 1). -/
def lawfulProposer (s : Situation) (r : Referrer) : Prop :=
  match s.care with
  | .hospital => r = .registeredTeam ∨
      (s.urgent = true ∧ (r = .emergencyDoctor ∨ r = .consultantSpecialist))
  | .consultative => r = .registeredTeam

/-- ZZO čl. 35 st. 1 and čl. 32 st. 1, read with čl. 71 tač. 7 and čl. 28 st. 2. Conditions: an
insured person ("Osigurano lice"), contributions paid (čl. 28 st. 2), access "u zdravstvenoj ustanovi
na sekundarnom i tercijarnom nivou zdravstvene zaštite u Republici sa kojom je Fond zaključio ugovor"
(čl. 35 st. 1; čl. 32 st. 2 likewise). Duty: the access rests on a proposer of `lawfulProposer`; care
had otherwise is "korišćenje zdravstvene zaštite u suprotnosti sa načinom i uslovima" (čl. 71
tač. 7), not provided by the insurance. -/
def accessOnTeamProposal : Norm Situation Referrer :=
  { source := zzoSrc "čl. 35 st. 1; čl. 32 st. 1; čl. 71 tač. 7",
    scope := fun s => s.insured = true ∧ s.contributionsPaid = true ∧
      s.targetSecondaryOrTertiary = true ∧ s.targetInRepublic = true ∧ s.targetContracted = true,
    deontic := .duty lawfulProposer }

/-- Pravilnik čl. 19 st. 3, read with čl. 2. Conditions: an insured person ("осигурано лице"),
contributions paid and an institution in the Republic with a contract (čl. 2), the referrer
"запослен у здравственој установи на примарном нивоу здравствене заштите са којом Фонд има закључен
уговор", the institution referred to "секундарног или терцијарног нивоа здравствене заштите са којом
Фонд има закључен уговор". Permission: "може осигурано лице упутити, односно издати упутницу" by the
psychiatrist/neuropsychiatrist, the physiatrist or the dentist. -/
def primarySpecialistReferral : Norm Situation Referrer :=
  { source := pravSrc "čl. 19 st. 3",
    scope := fun s => s.insured = true ∧ s.contributionsPaid = true ∧
      s.targetSecondaryOrTertiary = true ∧ s.targetInRepublic = true ∧ s.targetContracted = true ∧
      s.referrerAtContractedPrimary = true,
    deontic := .permission fun _ r =>
      r = .primaryPsychiatrist ∨ r = .primaryPhysiatrist ∨ r = .primaryDentist }

/-- The witness: an insured person with contributions paid, referred, not urgently, to hospital
treatment in a contracted secondary-level institution in the Republic by a specialist employed at a
contracted primary-level institution. -/
def witness : Situation :=
  { insured := true, contributionsPaid := true, care := .hospital,
    targetSecondaryOrTertiary := true, targetInRepublic := true, targetContracted := true,
    referrerAtContractedPrimary := true, urgent := false }

theorem collide : Collide primarySpecialistReferral accessOnTeamProposal witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl⟩,
    .primaryPsychiatrist, Or.inl rfl, ?_⟩
  show ¬ (Referrer.primaryPsychiatrist = .registeredTeam ∨
    (false = true ∧ (Referrer.primaryPsychiatrist = .emergencyDoctor ∨
      Referrer.primaryPsychiatrist = .consultantSpecialist)))
  decide

/-- A bylaw against its law, neither yielding: not settled either way. -/
theorem unsettled : ¬ Settled primarySpecialistReferral accessOnTeamProposal ∧
    ¬ Settled accessOnTeamProposal primarySpecialistReferral :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The law is the one to apply where they collide (*lex superior*). -/
theorem law_prevails : Prevails accessOnTeamProposal primarySpecialistReferral witness :=
  (superior_beats_posterior (a := accessOnTeamProposal) (b := primarySpecialistReferral) rfl
    (by decide) (fun h => h) (fun h => h) collide.2.1 collide.1).2

/-- An insured person, contributions paid, registered with a family-medicine team, is referred, not
urgently, by a psychiatrist of a contracted primary-level institution to hospital treatment in a
contracted secondary-level institution in the Republic. Pravilnik čl. 19 st. 3 allows insured access
on that referral; ZZO čl. 35 st. 1 (with čl. 71 tač. 7) allows it only on the registered team's
proposal (urgent cases aside). -/
theorem conflict : GenuineConflict primarySpecialistReferral accessOnTeamProposal :=
  ⟨witness, collide, unsettled⟩

/-- The same referral for specialist-consultative care: ZZO čl. 32 st. 1 names the registered team
only. -/
theorem conflict_consultative :
    GenuineConflict primarySpecialistReferral accessOnTeamProposal := by
  refine ⟨{ witness with care := .consultative }, ⟨?_, ?_, .primaryPsychiatrist, Or.inl rfl, ?_⟩,
    unsettled⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl⟩
  · show ¬ (Referrer.primaryPsychiatrist = .registeredTeam)
    decide

/-- Control: a referral by the registered team is always lawful under the law, for both kinds of
care, so the duty is no blanket ban; the collision comes only from the bylaw's added referrers. -/
theorem team_referral_lawful (s : Situation) : lawfulProposer s .registeredTeam := by
  unfold lawfulProposer
  cases s.care
  · exact Or.inl rfl
  · rfl

end BihLaw.Findings.Bih0149CrossCheck
