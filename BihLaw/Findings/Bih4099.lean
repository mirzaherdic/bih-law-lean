import BihLaw.Defects

/-!
# BIH-4099 (rejected): branch in Brčko District of a bank seated in the Federation: consent of the regulatory body of the District (FBiH Zakon o bankama čl. 16 st. 6, 7), which has no body of its own for banks: no impossible duty

Decided in MH-3556, with its twin BIH-4100 in the other entity's law. The two are never set against each other.

* FBiH law on banks (27/17) čl. 16 st. 6: 'Banka je dužna poslije izdavanja rješenja iz stava (11) ovog člana da se obrati regulatornoj instituciji RS, odnosno Brčko Distrikta u cilju dobivanja njihove saglasnosti.'
* St. 7: 'Banka je dužna Agenciji dostaviti Rješenje o odobrenju osnivanja organizacionog dijela izdato od institucije iz stava (6) ovog člana …'
* St. 5: the bank is 'Banka sa sjedištem u Federaciji' and the unit stands 'na teritoriji RS ili Brčko Distrikta'.
* Brčko law on banks ("BL") čl. 3 st. 2: 'Za osnivanje supsidijarnog lica otvaranje filijale, i predstavništva u Distriktu neophodno je da agencija za bankarstvo koja nadgleda rad domaće glavne banke izda dozvolu ili
  ovlaštenje, u skladu sa odgovarajućim zakonom o bankama entiteta.' Čl. 9 st. 1: 'Nadzor nad poslovanjem banke u Distriktu obavlja agencija za bankarstvo koja je izdala dozvolu ili ovlaštenje (u daljem tekstu:
  nadležna agencija za bankarstvo) …'

**Whom does the duty name? Read here: the body that is competent for banks in the District under the District's own law**, the agency of BL čl. 3 st. 2.
1. The District has laid down who that is, and its other laws keep to it: the foreign exchange law (čl. 50 st. 1) and the law on registration (čl. 23) name the two entity agencies and no other body.
2. The same law uses such words for a body that is not the District's own: a bank seated in Brčko that comes to the Federation files its licence 'izdatu od nadležnog organa RS, odnosno Brčko Distrikta' (čl. 17 st. 1 a). Under BL čl. 2 that licence
   comes from one of the entity agencies, so if only a body of the District counted, no bank seated there could ever open a branch in the Federation.
So the bank asks for the permit of BL čl. 3 st. 2 and files it. That the agency then receives a permit it gave itself makes the duty of little use, not impossible.

**The result does not depend on that reading.** If the words mean only a body of the District itself, they describe the recipient by a relation, and the approval is owed where there is such a body
(docs/method/defects.md; BIH-2023, 2111, 3958): `not_defect_if_own_body`. The duty keeps its cases in Republika Srpska.

**What the rejection rests on.** Both readings are inferences: neither law says what holds where the District has no body of its own. Read as asking for the approval of the District's own body in every case, the duty could not be met
(`impossible_if_own_body_always`).
-/

namespace BihLaw.Findings.Bih4099

/-- Where the bank, seated in the Federation, opens the unit. -/
inductive Place where
  | federation
  | rs
  | brcko
  | abroad
  deriving DecidableEq, Repr

inductive Body where
  /-- 'Agencija za bankarstvo Federacije Bosne i Hercegovine'. -/
  | fbihAgency
  /-- 'Agencija za bankarstvo Republike Srpske'. -/
  | rsAgency
  /-- A body for banks of Brčko District itself. No law of the District founds one. -/
  | districtOwn
  deriving DecidableEq, Repr

structure Case where
  place : Place
  /-- The bank's own agency has approved the unit (čl. 16 st. 11). -/
  approved : Bool
  deriving Repr

/-- The body whose permit the law of the place asks for. In the District it is the agency that supervises the parent bank (BL čl. 3 st. 2), here the FBiH agency. Abroad is outside the duty. -/
def Permits : Place → Body → Prop
  | .federation, .fbihAgency => True
  | .rs, .rsAgency => True
  | .brcko, .fbihAgency => True
  | _, _ => False

/-- The body that belongs to the territory itself. -/
def Own : Place → Body → Prop
  | .federation, .fbihAgency => True
  | .rs, .rsAgency => True
  | .brcko, .districtOwn => True
  | _, _ => False

/-- The body has been founded by a law. -/
def Founded : Body → Prop
  | .districtOwn => False
  | _ => True

/-- FBiH law on banks čl. 16 st. 6 and 7 (quoted above), with the bodies whose approval is owed left open as `owed`. Conditions: a unit in Republika Srpska or in the District; the approval of the bank's own agency. Conduct: the bodies whose approval the
bank obtains and delivers. Compliant: every approval owed is obtained and delivered; and an approval can be had only from a body that gives it under the law of the place. -/
def duty (owed : Place → Body → Prop) : Norm Case (Body → Prop) :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o bankama", gazette := "Službene novine Federacije BiH 27/17, 22/25, 59/26", article := "čl. 16 st. 6, 7" }
    scope := fun s => (s.place = .rs ∨ s.place = .brcko) ∧ s.approved = true
    deontic := .duty fun s c => (∀ b, owed s.place b → c b) ∧ ∀ b, c b → Permits s.place b }

/-- A branch in Brčko, approved by the bank's own agency. -/
def witness : Case := { place := .brcko, approved := true }

/-- The rejection: read as naming the body competent under the law of the place, the duty can be met wherever it governs. -/
theorem not_defect : ¬ ImpossibleDuty (duty Permits) :=
  not_impossibleDuty_of_meetable (n := duty Permits) rfl fun s _ => ⟨Permits s.place, fun _ h => h, fun _ h => h⟩

/-- In Brčko the duty then still asks for something: the permit of the agency named by BL čl. 3 st. 2. -/
theorem keeps_content :
    (duty Permits).applies witness ∧ ∀ c : Body → Prop, (∀ b, Permits witness.place b → c b) → c .fbihAgency :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, rfl⟩, fun _ h => h .fbihAgency trivial⟩

/-- The body that belongs to the territory, where there is one. -/
def OwnIfFounded (p : Place) (b : Body) : Prop := Own p b ∧ Founded b

/-- The same result if the words mean only a body of the territory itself and the approval is owed where there is one. -/
theorem not_defect_if_own_body : ¬ ImpossibleDuty (duty OwnIfFounded) :=
  not_impossibleDuty_of_meetable (n := duty OwnIfFounded) rfl fun s _ =>
    ⟨OwnIfFounded s.place, fun _ h => h, fun b h => by
      obtain ⟨p, _⟩ := s
      cases p <;> cases b <;> first | exact trivial | exact h.1 | exact h.2⟩

/-- On that reading the duty keeps its cases: in Republika Srpska the approval of the agency there is owed. -/
theorem keeps_cases :
    (duty OwnIfFounded).applies ⟨.rs, true⟩ ∧ OwnIfFounded .rs .rsAgency :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl⟩, trivial, trivial⟩

/-- The reading **not** taken, that of the candidate: the approval of the District's own body in every case. Then no conduct complies in Brčko. -/
theorem impossible_if_own_body_always : ImpossibleDuty (duty Own) :=
  (impossibleDuty_iff (n := duty Own) rfl).2
    ⟨witness, Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, rfl⟩, fun _ hc => hc.2 .districtOwn (hc.1 .districtOwn trivial)⟩

end BihLaw.Findings.Bih4099
