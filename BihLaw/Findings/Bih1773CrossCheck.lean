import BihLaw.Defeasible

/-!
# BIH-1773, cross-check

Second, independent formalization (MH-1581), written from the claim and the articles in `corpus/`,
before the first module was opened. Adult education law of Zeničko-dobojski kanton, čl. 50 st. 3, against Zakon o prekršajima FBiH, čl. 32 st. 4
read with čl. 12 st. 2 and čl. 113 st. 2.
-/

namespace BihLaw.Findings.Bih1773CrossCheck

/-- Who is held responsible for the misdemeanour. Čl. 10 st. 1 lists institutions, associations, 'privredni subjekti i druga pravna lica'; whether a sole trader is a 'privredni subjekt' here is left open by keeping both cases. -/
inductive Offender where
  /-- An organiser that is a legal person ('pravno lice'). -/
  | organiserLegalPerson
  /-- An organiser that is not one (a sole trader). -/
  | organiserNaturalPerson
  /-- The responsible person in the organiser, or anybody else. -/
  | other
  deriving DecidableEq

/-- Who imposes the sanction (Zakon o prekršajima čl. 16): the court by a decision, or the authorised
body by a misdemeanour order. -/
inductive Decider where
  | court
  | authorisedBody
  deriving DecidableEq

/-- The misdemeanours of čl. 50 st. 1, one by one. -/
inductive Offence where
  /-- Tač. a): acting against čl. 23 (who may be a learner). -/
  | against23
  /-- Tač. a): acting against čl. 27 (public documents). -/
  | against27
  /-- Tač. a): acting against čl. 28 (length of the programmes). -/
  | against28
  /-- Tač. a): acting against čl. 29 (teachers). -/
  | against29
  /-- Tač. a): acting against čl. 33 (documentation not kept). -/
  | against33
  /-- Tač. a): acting against čl. 34 (records). -/
  | against34
  /-- Tač. b): public funds spent for other purposes. -/
  | publicFunds
  /-- Tač. c): learners charged costs that public funds pay. -/
  | costsCharged
  /-- Any misdemeanour outside the paragraphs that čl. 50 st. 3 names. -/
  | outside
  deriving DecidableEq

/-- One misdemeanour case at the moment the sanction is chosen. -/
structure Situation where
  offender : Offender
  offence : Offence
  decider : Decider
  /-- The accused is found responsible for the misdemeanour (čl. 2, 10 and 79 of the Zakon o prekršajima). -/
  foundResponsible : Bool

/-- What is imposed on the accused besides the fine: nothing, or a ban on running the programmes
for a number of months. -/
inductive Measure where
  | noBan
  | programmeBan (months : Nat)
  deriving DecidableEq

/-- The misdemeanour is one of those čl. 50 st. 3 names. -/
def Offence.named : Offence → Prop
  | .outside => False
  | _ => True

/-- čl. 50 st. 3: "Za prekršaje iz stava (1) ovoga člana ustanovi za obrazovanje odraslih može se izreći zaštitna mjera zabrane izvođenja programa u trajanju od jedne do tri godine."

Conditions: the accused is the organiser ('ustanovi za obrazovanje odraslih'), found responsible for a misdemeanour of st. 1.
The paragraph does not ask for a legal person and does not say who imposes the measure.

Čl. 53 st. 1: "Početkom primjene ovog Zakona, odredbe istog imaju prednost u primjeni u odnosu na sve
druge propise koji se odnose na oblast obrazovanja odraslih." The Zakon o prekršajima does not
regulate adult education, and a cantonal law cannot put itself before a federal one. The clause is still given its
widest reach here, over every other act (`overrides`): it orders norms of one legal order only, so the
result is the same. -/
def ban : Norm Situation Measure where
  source :=
    { jurisdiction := .canton "Zeničko-dobojski"
      rank := .law
      act := "Zakon o obrazovanju odraslih"
      gazette := "Službene novine Zeničko-dobojskog kantona 5/14, 13/18"
      article := "čl. 50 st. 3" }
  enacted := 20141108
  scope s := (s.offender = .organiserLegalPerson ∨ s.offender = .organiserNaturalPerson) ∧
    s.offence.named ∧ s.foundResponsible = true
  overrides src := src.act ≠ "Zakon o obrazovanju odraslih"
  deontic := .permission fun _ m => ∃ months, m = .programmeBan months ∧ 12 ≤ months ∧ months ≤ 36

/-- Zakon o prekršajima čl. 32 st. 4: "Sud može zabraniti okrivljenom pravnom licu vršenje određene
djelatnosti ili narediti zatvaranje poslovnih prostorija ili nametnuti druga ograničenja u vršenju
djelatnosti pravnom licu u periodu do šest mjeseci koja se ukažu odgovarajućim u sprečavanju budućeg
činjenja prekršaja."

It binds the cantonal legislator and the court through čl. 12 st. 2 ("Organi ovlašteni za donošenje
propisa o prekršajima mogu propisivati samo kazne i zaštitne mjere predviđene ovim zakonom i u
granicama koje određuje ovaj zakon.") and čl. 113 st. 2 ("U slučaju da su drugi zakoni u Federaciji u
suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon."), kept here as `overrides`.

Conditions: the court decides, the accused is a legal person, found responsible. A ban on running
programmes of adult education is a ban on 'određene djelatnosti' (or a 'drugo ograničenje' of it), the
measure of čl. 28 st. 2 tač. 2, so not one of the 'dodatne vrste' that čl. 28 st. 3 lets other laws add.
That čl. 32 st. 3 has a lower limit for natural persons and st. 4 none does not matter here. -/
def limit : Norm Situation Measure where
  source :=
    { jurisdiction := .fbih
      rank := .law
      act := "Zakon o prekršajima"
      gazette := "Službene novine Federacije BiH 63/14, 19/25"
      article := "čl. 32 st. 4 (čl. 12 st. 2, čl. 113 st. 2)" }
  enacted := 20140814
  scope s := s.decider = .court ∧ s.offender = .organiserLegalPerson ∧ s.foundResponsible = true
  overrides src := src.rank = .law ∧ (src.jurisdiction = .fbih ∨ ∃ n, src.jurisdiction = .canton n)
  deontic := .duty fun _ m => ∀ months, m = .programmeBan months → months ≤ 6

/-- An adult education centre keeps no documentation (čl. 33) and the court finds it responsible. -/
def witness : Situation :=
  { offender := .organiserLegalPerson
    offence := .against33
    decider := .court
    foundResponsible := true }

/-- The witness: an adult education centre keeps no documentation (čl. 33) and the court finds it responsible. It falls under čl. 50 st. 3 (the organiser, a misdemeanour the
paragraph names) and under čl. 32 st. 4 (a court, an accused legal person). The canton allows a ban of
twelve months, which the federal law forbids. The norms belong to two legal orders and neither gives
way in its own words, so no reconciling rule settles them; čl. 113 st. 2 names the norm to apply, which leaves the
cantonal provision unlawful, not harmless. -/
theorem conflict : GenuineConflict ban limit := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, unsettled_of_order_ne ?_ ?_ ?_⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, trivial, rfl⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩
  · refine ⟨.programmeBan 12, ⟨12, rfl, by decide, by decide⟩, ?_⟩
    intro h
    exact absurd (h 12 rfl) (by decide)
  · intro h
    cases h
  · exact fun h => h
  · exact fun h => h

/-- The ranges do not touch: every ban the canton allows is longer than the federal limit, so the
collision does not depend on the length chosen. -/
theorem every_allowed_ban_exceeds {months : Nat} (h : 12 ≤ months ∧ months ≤ 36) : ¬ months ≤ 6 := by
  omega

/-- Control: against an organiser that is not a legal person čl. 32 st. 4 says nothing, and the two
norms do not collide. -/
theorem no_collision_without_legal_person {s : Situation} (h : s.offender ≠ .organiserLegalPerson) :
    ¬ Collide ban limit s :=
  fun hc => h hc.2.1.1.2.1

end BihLaw.Findings.Bih1773CrossCheck
