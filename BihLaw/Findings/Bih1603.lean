import BihLaw.Defects

/-!
# BIH-1603 (rejected): the programme of activities the holder of preparation makes before the decision that appoints the holder

Uredba o jedinstvenoj metodologiji za izradu planskih dokumenata (Službene novine Federacije BiH 63/04, 50/07, 84/10). Formalized in MH-1170.

* čl. 5: "Prije donošenja Odluke o pristupanju izradi planskih dokumenata nosioc pripreme radi Program i plan aktivnosti za pripremu i izradu
  planskog dokumenta."
* čl. 3: "Nosioc pripreme planskog dokumenta (u daljem tekstu: nosioc pripreme) imenuje se odlukom o pristupanju izradi ili izmjeni planskog
  dokumenta, u skladu sa odredbama člana 24. Zakona o prostornom planiranju i korištenju zemljišta …".
* That law (2/06 … 72/24) čl. 23 st. 2 tač. 8: the starting decision contains the 'nosioca pripreme za izradu planskog dokumenta'; čl. 24 st. 2:
  for documents the Parliament adopts the holder is the Ministry; st. 4: for cantonal and municipal documents it 'utvrđuje se kantonalnim
  zakonom'.
* Unsko-sanski kanton, Zakon o prostornom uređenju i građenju čl. 47 st. 4: for documents of a municipal council the holder 'utvrđuje se
  općinskim propisom, odnosno odlukom o pristupanju izradi planskog dokumenta'. So there may be nobody fixed in advance.

**Why the duty can be met.** Čl. 5 asks two things of the programme: that it is made before the decision, and that its maker is the holder of
preparation. The holder is the body the decision names (čl. 3), and no provision read keeps the council from naming the body that prepared the
programme. A municipal service makes it, the council starts the plan and names that service: the holder has made the programme, and before the
decision. Where a rule fixes the holder in advance, that body makes it.

* **The narrower reading**, that čl. 5 binds only a body that already is the holder: then it governs only cases where the holder is fixed in
  advance and can be met there (`meetable_if_binds_only_holder`). In the case of the candidate it would bind nobody; that is no impossible duty.
* **The reading not taken**: čl. 5 governs every plan and yet asks that the maker *already have the status* when making the programme. Only then
  is it impossible where nobody is fixed in advance (`impossible_if_status_needed_before`). Čl. 5 names the maker, it does not say from when
  the maker must have been appointed.
-/

namespace BihLaw.Findings.Bih1603

open BihLaw

/-- Bodies that may prepare a plan, by number. -/
abbrev Body := Nat

/-- A planning document that is to be started. -/
structure Start where
  /-- the body a law or a municipal regulation fixes as the holder in advance, if any -/
  fixed : Option Body

/-- What is done. -/
structure Steps where
  /-- the body that makes the programme and plan of activities -/
  maker : Body
  /-- the programme is made before the starting decision is adopted -/
  beforeDecision : Bool
  /-- the body the starting decision names as the holder of preparation (čl. 3; law čl. 23 st. 2 tač. 8) -/
  named : Body

/-- The naming follows law čl. 24: where the holder is fixed in advance, the decision names that body. -/
def lawfulNaming (s : Start) (c : Steps) : Prop := ∀ b, s.fixed = some b → c.named = b

def src : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Uredba o jedinstvenoj metodologiji za izradu planskih dokumenata",
    gazette := "Službene novine Federacije BiH 63/04, 50/07, 84/10", article := "čl. 5" }

/-- What čl. 5 asks: the programme is made before the decision, by the holder, the body the decision names (čl. 3) as the law has it. -/
def complies (s : Start) (c : Steps) : Prop :=
  c.beforeDecision = true ∧ c.maker = c.named ∧ lawfulNaming s c

/-- čl. 5 (quoted above). It governs every planning document that is to be started. -/
def duty : Norm Start Steps :=
  { source := src, scope := fun _ => True, deontic := .duty complies }

/-- The duty can be met for every plan: the fixed holder makes the programme, or any body that the decision then names. -/
theorem meetable : ¬ ImpossibleDuty duty := by
  refine not_impossibleDuty_of_meetable (n := duty) rfl ?_
  intro s _
  cases h : s.fixed with
  | some b => exact ⟨⟨b, true, b⟩, rfl, rfl, fun b' hb => Option.some.inj (h.symm.trans hb)⟩
  | none => exact ⟨⟨0, true, 0⟩, rfl, rfl, fun b' hb => Option.noConfusion (h.symm.trans hb)⟩

/-- The maker already has the status of holder when making the programme: before the decision only a body fixed in advance has it. -/
def alreadyHolder (s : Start) (c : Steps) : Prop := s.fixed = some c.maker

/-- The narrower reading: čl. 5 binds only a body that already is the holder. -/
def dutyOfHolder : Norm Start Steps :=
  { source := src, scope := fun s => ∃ b, s.fixed = some b,
    deontic := .duty fun s c => complies s c ∧ alreadyHolder s c }

theorem meetable_if_binds_only_holder : ¬ ImpossibleDuty dutyOfHolder := by
  refine not_impossibleDuty_of_meetable (n := dutyOfHolder) rfl ?_
  intro s ⟨⟨b, hb⟩, _⟩
  exact ⟨⟨b, true, b⟩, ⟨rfl, rfl, fun b' hb' => Option.some.inj (hb.symm.trans hb')⟩, hb⟩

/-- The reading not taken: every plan is governed, and the maker must already be the holder. -/
def dutyWithStatus : Norm Start Steps :=
  { source := src, scope := fun _ => True,
    deontic := .duty fun s c => complies s c ∧ alreadyHolder s c }

theorem impossible_if_status_needed_before : ImpossibleDuty dutyWithStatus :=
  (impossibleDuty_iff (n := dutyWithStatus) rfl).2
    ⟨⟨none⟩, Norm.applies_of_no_exceptions rfl trivial, fun _ h => Option.noConfusion h.2⟩

end BihLaw.Findings.Bih1603
