import BihLaw.Defeasible

/-!
# BIH-0389, cross-check (MH-1840)

Second formalization, written without reading `BihLaw.Findings.Bih0389` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1840 and the text in `corpus/`.

**The federal law** (Zakon o zdravstvenoj zaštiti, 46/10, 75/13). Čl. 57 st. 1: an institution may work "ako nadležno ministarstvo
zdravstva rješenjem utvrdi da su ispunjeni uslovi propisani zakonom za obavljanje zdravstvene djelatnosti"; st. 3: for the
institutions of čl. 53 st. 4 (a canton's hospital among them) the cantonal minister does so. The conditions are those of čl. 55
and, for a cantonal hospital, čl. 100 st. 1: "pored uslova predviđenih za opštu i specijalnu bolnicu, ispunjava posteljne,
dijagnostičke i druge uslove utvrđene kantonalnim zakonom". Čl. 56 st. 1: the founder must "da priloži mišljenje o opravdanosti
osnivanja"; the public health institute and the chamber give it. Čl. 58 applies čl. 56 and 57 to an extension or change of
activity, and čl. 59 st. 1 adds the minister's consent for an institution a canton founded.

**The cantonal rulebook** (Pravilnik o uvjetima za rad Kantonalne bolnice, 21/17, 24/20). Čl. 91 st. 2: "Uz zahtjev iz stava 1. ovog
člana podnosi se slijedeća dokumentacija: … f) pozitivno mišljenje nadležne komore izdato u smislu člana 56. Zakona o zdravstvenoj
zaštiti, g) pozitivno mišljenje nadležnog zavoda za javno zdravstvo izdato u smislu člana 56. Zakona o zdravstvenoj zaštiti". The
minister acts "po prijemu uredno dokumentiranog zahtjeva" (čl. 92 st. 1) and decides "na osnovu podnijetog dokumentiranog zahtjeva"
(čl. 93 st. 1).

**Reading: the law's opinion need not be favourable.** Čl. 56 says 'mišljenje', where čl. 162 st. 1 tač. 9 of the same law asks for a
'pozitivno mišljenje'; and an opinion must be obtained, not followed (Zakon o upravnom postupku FBiH čl. 202 st. 4).

**Could the favourable opinion be one of the 'drugi uslovi' of čl. 100?** Those are set by cantonal law, and the USK Zakon o uvjetima
za rad Kantonalne bolnice (12/17) čl. 5 st. 1 leaves to the rulebook the conditions of space, equipment and staff, the bed,
diagnostic 'i druge uvjete koje treba ispunjavati Kantonalna bolnica', and internal organisation: what the hospital must be, not
what others think of it. The rulebook itself does not present the opinions as such a condition but as those 'u smislu člana 56'. So the
hospital's own conditions are kept in one field, and the opinions apart from it. Čl. 7 of the cantonal law applies the federal law
to the fulfilment of these conditions, so it gives no way out of čl. 56 either.

**Left out alike for both norms**: tertiary care (čl. 100 st. 2, verified by the Federal Ministry) and a hospital the Federation
co-founds (čl. 57 st. 2). The situations are requests of the canton's own hospital for its other work.
-/

namespace BihLaw.Findings.Bih0389CrossCheck

open BihLaw

/-- An opinion of čl. 56. -/
inductive Opinion where
  | missing
  | favourable
  | unfavourable
  deriving DecidableEq, Repr

/-- Why the hospital asks for verification. -/
inductive Occasion where
  | founding
  | extension
  | change
  /-- verification of the work it already does, e.g. to align with the rulebook (čl. 95 of the rulebook) -/
  | existingWork
  deriving DecidableEq, Repr

/-- A request of the Una-Sana Canton's hospital to the cantonal minister, for work other than tertiary care. -/
structure Situation where
  occasion : Occasion
  /-- made while the rulebook is in force -/
  underRulebook : Bool
  /-- čl. 55 st. 1 item 1 -/
  staff : Bool
  /-- item 2 -/
  equipment : Bool
  /-- item 3 -/
  premises : Bool
  /-- item 4 -/
  medicines : Bool
  /-- item 5 -/
  safetyStandards : Bool
  /-- item 6 -/
  medicalWaste : Bool
  /-- čl. 55 st. 4: the federal rulebook's closer conditions -/
  closerConditions : Bool
  /-- čl. 55 st. 5: uses sources of ionizing radiation -/
  radiation : Bool
  /-- čl. 55 st. 5: meets the radiation rules and has the agency's approval -/
  radiationApproved : Bool
  /-- čl. 100 st. 1: the conditions for a general and a special hospital (čl. 98, 99, 102) -/
  hospitalConditions : Bool
  /-- čl. 100 st. 1: the bed, diagnostic and other conditions set under the cantonal law (its čl. 5) -/
  cantonalConditions : Bool
  /-- the minister's consent to the extension or change (čl. 59 st. 1) -/
  consent : Bool
  /-- the chamber's opinion; with several chambers (čl. 56 st. 4) `missing` if one is missing, `favourable` only if all are -/
  chamber : Opinion
  /-- the public health institute's opinion -/
  institute : Opinion
  /-- every other document of čl. 91 st. 2 due (a to e, h, i; d only as st. 3 says) is enclosed -/
  otherDocuments : Bool
  deriving DecidableEq, Repr

/-- The minister's decision on the request. -/
inductive Decision where
  | conditionsMet
  | refused
  deriving DecidableEq, Repr

/-- The conditions set for the hospital by čl. 55 and 100 of the federal law and what they refer to. -/
def LawfulConditions (s : Situation) : Prop :=
  s.staff = true ∧ s.equipment = true ∧ s.premises = true ∧ s.medicines = true ∧ s.safetyStandards = true ∧
    s.medicalWaste = true ∧ s.closerConditions = true ∧ (s.radiation = true → s.radiationApproved = true) ∧
    s.hospitalConditions = true ∧ s.cantonalConditions = true

/-- Čl. 57 st. 1 and 3 with čl. 55, 56, 58, 59 and 100: where the conditions are met, the opinions are enclosed (whatever they
say; čl. 56 asks for them on founding, čl. 58 on extension and change) and the minister consented to an extension or change, the
cantonal minister may find the conditions met. In force from 10. 8. 2010. -/
def law : Norm Situation Decision where
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o zdravstvenoj zaštiti"
      gazette := "Službene novine Federacije BiH 46/10, 75/13"
      article := "čl. 57 st. 1" }
  enacted := 20100810
  scope s := LawfulConditions s ∧
    (s.occasion ≠ .existingWork → s.chamber ≠ .missing ∧ s.institute ≠ .missing) ∧
    (s.occasion = .extension ∨ s.occasion = .change → s.consent = true)
  deontic := .permission fun _ d => d = .conditionsMet

/-- The request is documented as čl. 91 st. 2 asks, items f and g written out. -/
def Documented (s : Situation) : Prop :=
  s.otherDocuments = true ∧ s.chamber = .favourable ∧ s.institute = .favourable

/-- Čl. 91 st. 2 with čl. 92 st. 1 and 93 st. 1: the minister may find the conditions met only on a request documented as čl. 91
asks. In force from 8. 12. 2017 (čl. 96, 21/17 of 30. 11. 2017). -/
def rulebook : Norm Situation Decision where
  source :=
    { jurisdiction := .canton "Unsko-sanski", rank := .bylaw
      act := "Pravilnik o uvjetima za rad Kantonalne bolnice"
      gazette := "Službeni glasnik Unsko-sanskog kantona 21/17, 24/20"
      article := "čl. 91 st. 2" }
  enacted := 20171208
  scope s := s.underRulebook = true
  deontic := .duty fun s d => d = .conditionsMet → Documented s

/-- The hospital extends its activity: every condition met, consent given, every other document enclosed, both opinions
obtained and one of them unfavourable. -/
def witness (chamber institute : Opinion) : Situation where
  occasion := .extension
  underRulebook := true
  staff := true
  equipment := true
  premises := true
  medicines := true
  safetyStandards := true
  medicalWaste := true
  closerConditions := true
  radiation := false
  radiationApproved := false
  hospitalConditions := true
  cantonalConditions := true
  consent := true
  chamber := chamber
  institute := institute
  otherDocuments := true

/-- The clash in any such extension where both opinions were given and not both are favourable. -/
theorem conflictAt {c i : Opinion} (hc : c ≠ .missing) (hi : i ≠ .missing) (h : ¬ (c = .favourable ∧ i = .favourable)) :
    GenuineConflictAt law rulebook (witness c i) :=
  ⟨⟨Norm.applies_of_no_exceptions rfl (by simp [law, LawfulConditions, witness, hc, hi]),
      Norm.applies_of_no_exceptions rfl rfl,
      .conditionsMet, rfl, fun hd => h (hd rfl).2⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The hospital extends its activity, the institute is in favour and the chamber against. The federal law asked for the opinions
and has them, and every condition is met, so the minister may find so; the rulebook does not let the minister decide so without
the chamber's favourable opinion. The norms are of two legal orders and neither gives way. -/
theorem conflict : GenuineConflict law rulebook :=
  ⟨witness .unfavourable .favourable, conflictAt (by decide) (by decide) (by decide)⟩

/-- The same with the public health institute's opinion alone unfavourable (item g). -/
theorem conflict_institute : GenuineConflict law rulebook :=
  ⟨witness .favourable .unfavourable, conflictAt (by decide) (by decide) (by decide)⟩

end BihLaw.Findings.Bih0389CrossCheck
