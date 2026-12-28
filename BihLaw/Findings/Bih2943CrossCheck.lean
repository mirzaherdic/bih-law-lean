import BihLaw.Defeasible

/-!
# BIH-2943, cross-check (MH-2763)

Second formalization, made from the claim and the two laws alone (`docs/method/cross-check.md`).

Hercegovačko-neretvanski kanton, Zakon o oružju i municiji, čl. 69 st. 4: beside the fine, a ban on the
activity 'izriče se' for six months. FBiH Zakon o prekršajima čl. 32 st. 3 and 4: the court 'može' ban the
activity, a natural person's only if it finds a danger of new misdemeanours, a legal person's for up to six
months. The federal law binds the canton as lawmaker (čl. 12 st. 2) and the court (čl. 113 st. 2).
-/

namespace BihLaw.Findings.Bih2943CrossCheck

/-- Who is found responsible. An entrepreneur ('poduzetnik') is a natural person who carries on a business; the
federal law calls that person 'osoba koja obavlja samostalnu poslovnu djelatnost - obrt' (čl. 22 st. 4 and 6). -/
inductive Offender where
  | legalPerson
  | entrepreneur
  | responsiblePerson
  deriving DecidableEq

/-- Who decides on the misdemeanour: a court by a ruling, or an authorised body by a misdemeanour order
(Zakon o prekršajima čl. 16). -/
inductive Decider where
  | court
  | authorisedBody
  deriving DecidableEq

/-- One decision on a misdemeanour. The last three fields are findings the decider makes ('ako sud utvrdi'), not
the opinion of the reader. -/
structure Case where
  decider : Decider
  offender : Offender
  /-- The offender is responsible for a misdemeanour of čl. 69 st. 1 of the weapons law. -/
  weaponsMisdemeanour : Bool
  /-- A fine is imposed ('uz novčanu kaznu'), not a conditional sentence. -/
  fineImposed : Bool
  /-- 'počinilo prekršaj vršeći takav poziv, djelatnost ili dužnost'. -/
  committedInActivity : Bool
  /-- The court finds that letting the offender go on 'moglo rezultirati počinjenjem prekršaja u budućnosti'. -/
  dangerFound : Bool
  /-- The court finds the ban 'odgovarajućim u sprečavanju budućeg činjenja prekršaja' (legal persons). -/
  foundAppropriate : Bool
  /-- At least 18 (natural persons only; added after the comparison with the first module). -/
  adult : Bool

/-- What the decision says on the activity: no ban, or a ban for so many months. -/
inductive Decision where
  | noBan
  | ban (months : Nat)
  deriving DecidableEq

def zpAct : String := "Zakon o prekršajima"

def zpSource (article : String) : Source where
  jurisdiction := .fbih
  rank := .law
  act := zpAct
  gazette := "Službene novine Federacije BiH 63/14, 19/25"
  article := article

def weaponsSource : Source where
  jurisdiction := .canton "Hercegovačko-neretvanski"
  rank := .law
  act := "Zakon o oružju i municiji u Hercegovačko-neretvanskom kantonu"
  gazette := "Službene novine Hercegovačko-neretvanskog kantona 5/17, 5/20"
  article := "čl. 69 st. 4"

/-- What čl. 32 leaves to the court.
* st. 3 (natural person): 'Sud može okrivljenom fizičkom licu zabraniti vršenje poziva, djelatnosti ili dužnosti ako
  je počinilo prekršaj vršeći takav poziv, djelatnost ili dužnost i ako sud utvrdi da bi dopuštanje okrivljenom da i
  dalje vrši takav poziv, djelatnost ili dužnost moglo rezultirati počinjenjem prekršaja u budućnosti'; 'u trajanju od
  tri mjeseca do jedne godine'.
* st. 4 (legal person): 'Sud može zabraniti okrivljenom pravnom licu vršenje određene djelatnosti … u periodu do šest
  mjeseci koja se ukažu odgovarajućim u sprečavanju budućeg činjenja prekršaja'.
'Može': the court may always leave the ban out. -/
def courtMay (s : Case) : Decision → Prop
  | .noBan => True
  | .ban m =>
    match s.offender with
    | .entrepreneur => s.committedInActivity = true ∧ s.dangerFound = true ∧ 3 ≤ m ∧ m ≤ 12
    | .legalPerson => s.foundAppropriate = true ∧ 0 < m ∧ m ≤ 6
    | .responsiblePerson => False

/-- A court rules on the misdemeanour of a legal person or of a natural person who carries on a business. A
responsible person has rules of their own (čl. 32 st. 1 and 2) and is outside this norm. Čl. 15 st. 1 with čl. 12
st. 1: the federal law governs cantonal misdemeanours too. An entrepreneur is an adult: čl. 40 st. 1 does not list
čl. 32 among the articles applied to minors. -/
def federalScope (s : Case) : Prop :=
  s.decider = .court ∧ s.offender ≠ .responsiblePerson ∧ (s.offender = .entrepreneur → s.adult = true)

/-- Zakon o prekršajima čl. 32 st. 3 and 4, as a permission. Čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji
u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon' (`overrides`; across legal orders the framework does
not count it as settling). In force 14. 8. 2014. -/
def federal : Norm Case Decision where
  source := zpSource "čl. 32 st. 3 i 4, čl. 12 st. 2, čl. 113 st. 2"
  enacted := 20140814
  scope := federalScope
  overrides := fun src => src.act ≠ zpAct
  deontic := .permission courtMay

/-- Weapons law čl. 69 st. 4: 'Za prekršaje iz stava (1) ovog člana, uz novčanu kaznu, izriče se i zaštitna mjera
zabrane obavljanja djelatnosti prometa, popravljanja i prepravljanja oružja ili vođenja civilnog strelišta, u trajanju
od šest mjeseci.' Conditions: a misdemeanour of st. 1, a fine, and an offender who can have such an activity: the
legal person of st. 1 or the entrepreneur, whom st. 3 fines for the same misdemeanours and the article's title names
beside 'zaštitna mjera'. The paragraph asks for no finding of the court. In force 15. 6. 2017. -/
def cantonalScope (s : Case) : Prop :=
  s.weaponsMisdemeanour = true ∧ s.fineImposed = true ∧ s.offender ≠ .responsiblePerson

def cantonal : Norm Case Decision where
  source := weaponsSource
  enacted := 20170615
  scope := cantonalScope
  deontic := .duty fun _ d => d = .ban 6

/-- An entrepreneur licensed to repair weapons did not store them locked away. The court fines them and finds no
danger that going on with the trade leads to new misdemeanours. -/
def witness : Case where
  decider := .court
  offender := .entrepreneur
  weaponsMisdemeanour := true
  fineImposed := true
  committedInActivity := true
  dangerFound := false
  foundAppropriate := false
  adult := true

/-- Wherever both paragraphs govern, they collide: the court may leave the ban out, and the canton orders it. This
holds for a legal person and for an entrepreneur, whatever the court finds on the danger. -/
theorem collide_everywhere (s : Case) (hf : federalScope s) (hc : cantonalScope s) :
    Collide federal cantonal s :=
  ⟨Norm.applies_of_no_exceptions rfl hf, Norm.applies_of_no_exceptions rfl hc,
    .noBan, trivial, fun h => Decision.noConfusion h⟩

theorem unsettled : ¬ Settled federal cantonal ∧ ¬ Settled cantonal federal :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- **The conflict.** In the witness case (an entrepreneur, no danger found) čl. 32 st. 3 lets the court impose no ban,
and čl. 69 st. 4 orders one of six months. Both govern: a court rules on a fined misdemeanour of čl. 69 st. 1. The
laws are of two legal orders and neither gives way by its own words. -/
theorem conflict : GenuineConflict federal cantonal :=
  ⟨witness, collide_everywhere witness ⟨rfl, by decide, fun _ => rfl⟩ ⟨rfl, rfl, by decide⟩, unsettled⟩

/-- The same for a legal person (čl. 32 st. 4), even where the court finds the ban appropriate. -/
theorem conflict_legal_person :
    GenuineConflictAt federal cantonal
      { witness with offender := .legalPerson, dangerFound := true, foundAppropriate := true } :=
  ⟨collide_everywhere _ ⟨rfl, by decide, fun _ => rfl⟩ ⟨rfl, rfl, by decide⟩, unsettled⟩

/-- The conflict for a legal person, the case the first module's `conflict` proves (stated in this form after the
comparison). -/
theorem conflict_company : GenuineConflict federal cantonal :=
  ⟨_, conflict_legal_person⟩

/-! ## Controls: weaker readings -/

/-- Čl. 32 read only as an outer limit: a law may order a ban the court could impose, and the court keeps to
`courtMay` (čl. 12 st. 2; čl. 30 speaks of measures 'za koje je propisano da će se izreći u određenom trajanju'). -/
def federalLimit : Norm Case Decision :=
  { federal with deontic := .duty courtMay }

/-- On that reading the entrepreneur's case still collides: without the finding of danger there is no ban to order. -/
theorem conflict_if_outer_limit : GenuineConflict federalLimit cantonal := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, fun _ => rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩, ?_⟩, ?_⟩
  · intro c ⟨h, h'⟩
    change c = .ban 6 at h'
    subst h'
    exact Bool.noConfusion h.2.1
  · exact unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- On that reading nothing collides for a legal person for whom the court finds the ban appropriate: six months are
within 'do šest mjeseci'. -/
theorem no_collision_legal_person_if_outer_limit (s : Case) (ho : s.offender = .legalPerson)
    (ha : s.foundAppropriate = true) : ¬ Collide federalLimit cantonal s := by
  intro ⟨_, _, h⟩
  refine h (.ban 6) ⟨?_, rfl⟩
  simp [courtMay, ho, ha]

/-- 'Izriče se' read as a power only (čl. 66 and 67 of the weapons law write 'obavezno se izriče', čl. 69 does not):
the court may impose the six months or leave them out. -/
def cantonalPower : Norm Case Decision :=
  { cantonal with deontic := .permission fun _ d => d = .noBan ∨ d = .ban 6 }

/-- Even then the entrepreneur's case collides with the limit of čl. 32 st. 3: the canton allows a ban without the
finding of danger. -/
theorem conflict_if_power_only : GenuineConflict cantonalPower federalLimit := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, fun _ => rfl⟩, .ban 6, Or.inr rfl, ?_⟩, ?_⟩
  · intro h
    exact Bool.noConfusion h.2.1
  · exact unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- But read as a power against čl. 32 as a permission, nothing collides. -/
theorem no_collision_if_both_powers (s : Case) : ¬ Collide cantonalPower federal s :=
  fun h => h.2.2

/-- If čl. 32 gave way to what the law laying down the misdemeanour says (its st. 2 has such words, 'Ako propisom kojim
se određuje prekršaj nije drugačije određeno', for responsible persons only), the canton's rule would prevail. St. 3
and 4 have no such words, so this is not the reading taken. -/
def federalYielding : Norm Case Decision :=
  { federal with yields := fun src => src = weaponsSource, overrides := fun _ => False }

theorem settled_if_federal_yields : Settled cantonal federalYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Jurisdiction.noConfusion hp.1
  | posterior => exact Jurisdiction.noConfusion hp.1
  | superior => exact hp.2 rfl
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

end BihLaw.Findings.Bih2943CrossCheck
