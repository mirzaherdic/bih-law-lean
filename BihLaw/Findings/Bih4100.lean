import BihLaw.Defects

/-!
# BIH-4100 (rejected): branch in Brčko District of a bank seated in Republika Srpska: consent of the regulatory body of the District (RS Zakon o bankama čl. 20 st. 6, 7), which has no body of its own for banks: no impossible duty

Decided in MH-3556, with its twin BIH-4099 in the other entity's law. The two are never set against each other.

* RS law on banks (4/17) čl. 20 st. 6: 'Nakon dobijanja odobrenja Agencije, po osnovu zahtjeva iz stava 5. ovog člana, banka je dužna da se obrati regulatornom organu Federacije Bosne i Hercegovine ili Brčko Distrikta Bosne i
  Hercegovine radi dobijanja odobrenja tog organa.'
* St. 7: 'Banka je dužna da Agenciji dostavi odobrenje iz stava 6. ovog člana …'
* St. 5: the unit stands 'u Federaciji Bosne i Hercegovine ili Brčko Distriktu Bosne i Hercegovine'.
* Brčko law on banks ("BL") čl. 3 st. 2: 'Za osnivanje supsidijarnog lica otvaranje filijale, i predstavništva u Distriktu neophodno je da agencija za bankarstvo koja nadgleda rad domaće glavne banke izda dozvolu ili
  ovlaštenje, u skladu sa odgovarajućim zakonom o bankama entiteta.' Čl. 9 st. 1: 'Nadzor nad poslovanjem banke u Distriktu obavlja agencija za bankarstvo koja je izdala dozvolu ili ovlaštenje (u daljem tekstu:
  nadležna agencija za bankarstvo) …'

**Whom does the duty name? Read here: the body that is competent for banks in the District under the District's own law**, the agency of BL čl. 3 st. 2.
1. The District has laid down who that is, and its other laws keep to it: the foreign exchange law (čl. 50 st. 1) and the law on registration (čl. 23) name the two entity agencies and no other body.
2. The same law knows no third agency: the supervision of what a bank does through units 'otvorenih u Federaciji Bosne i Hercegovine i Brčko Distriktu Bosne i Hercegovine' is a matter of cooperation with the FBiH agency alone (čl. 181 st. 6). And a bank
   seated in Brčko that comes to Republika Srpska files the licence of the 'nadležnog regulatornog organa' (čl. 22 st. 1 t. 2), which under BL čl. 2 is one of the entity agencies.
So the bank asks for the permit of BL čl. 3 st. 2 and files it. That the agency then receives a permit it gave itself makes the duty of little use, not impossible.

**The result does not depend on that reading.** If the words mean only a body of the District itself, they describe the recipient by a relation, and the approval is owed where there is such a body
(docs/method/defects.md; BIH-2023, 2111, 3958): `not_defect_if_own_body`. The duty keeps its cases in the Federation.

**What the rejection rests on.** Both readings are inferences: neither law says what holds where the District has no body of its own. Read as asking for the approval of the District's own body in every case, the duty could not be met
(`impossible_if_own_body_always`).
-/

namespace BihLaw.Findings.Bih4100

/-- Where the bank, seated in Republika Srpska, opens the unit. -/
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
  /-- The bank's own agency has approved the unit (čl. 20 st. 9). -/
  approved : Bool
  deriving Repr

/-- The body whose permit the law of the place asks for. In the District it is the agency that supervises the parent bank (BL čl. 3 st. 2), here the RS agency. Abroad is outside the duty. -/
def Permits : Place → Body → Prop
  | .federation, .fbihAgency => True
  | .rs, .rsAgency => True
  | .brcko, .rsAgency => True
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

/-- RS law on banks čl. 20 st. 6 and 7 (quoted above), with the bodies whose approval is owed left open as `owed`. Conditions: a unit in the Federation or in the District; the approval of the bank's own agency. Conduct: the bodies whose approval the
bank obtains and delivers. Compliant: every approval owed is obtained and delivered; and an approval can be had only from a body that gives it under the law of the place. -/
def duty (owed : Place → Body → Prop) : Norm Case (Body → Prop) :=
  { source := { jurisdiction := .rs, rank := .law, act := "Zakon o bankama Republike Srpske", gazette := "Službeni glasnik Republike Srpske 4/17, 19/18, 54/19, 63/24, 45/25", article := "čl. 20 st. 6, 7" }
    scope := fun s => (s.place = .federation ∨ s.place = .brcko) ∧ s.approved = true
    deontic := .duty fun s c => (∀ b, owed s.place b → c b) ∧ ∀ b, c b → Permits s.place b }

/-- A branch in Brčko, approved by the bank's own agency. -/
def witness : Case := { place := .brcko, approved := true }

/-- The rejection: read as naming the body competent under the law of the place, the duty can be met wherever it governs. -/
theorem not_defect : ¬ ImpossibleDuty (duty Permits) :=
  not_impossibleDuty_of_meetable (n := duty Permits) rfl fun s _ => ⟨Permits s.place, fun _ h => h, fun _ h => h⟩

/-- In Brčko the duty then still asks for something: the permit of the agency named by BL čl. 3 st. 2. -/
theorem keeps_content :
    (duty Permits).applies witness ∧ ∀ c : Body → Prop, (∀ b, Permits witness.place b → c b) → c .rsAgency :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, rfl⟩, fun _ h => h .rsAgency trivial⟩

/-- The body that belongs to the territory, where there is one. -/
def OwnIfFounded (p : Place) (b : Body) : Prop := Own p b ∧ Founded b

/-- The same result if the words mean only a body of the territory itself and the approval is owed where there is one. -/
theorem not_defect_if_own_body : ¬ ImpossibleDuty (duty OwnIfFounded) :=
  not_impossibleDuty_of_meetable (n := duty OwnIfFounded) rfl fun s _ =>
    ⟨OwnIfFounded s.place, fun _ h => h, fun b h => by
      obtain ⟨p, _⟩ := s
      cases p <;> cases b <;> first | exact trivial | exact h.1 | exact h.2⟩

/-- On that reading the duty keeps its cases: in the Federation the approval of the agency there is owed. -/
theorem keeps_cases :
    (duty OwnIfFounded).applies ⟨.federation, true⟩ ∧ OwnIfFounded .federation .fbihAgency :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl⟩, trivial, trivial⟩

/-- The reading **not** taken, that of the candidate: the approval of the District's own body in every case. Then no conduct complies in Brčko. -/
theorem impossible_if_own_body_always : ImpossibleDuty (duty Own) :=
  (impossibleDuty_iff (n := duty Own) rfl).2
    ⟨witness, Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, rfl⟩, fun _ hc => hc.2 .districtOwn (hc.1 .districtOwn trivial)⟩

end BihLaw.Findings.Bih4100
