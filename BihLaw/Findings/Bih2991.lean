import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2991: the secretary's fee in the Srednjobosanski kanton Commission for appeals: half of a member's fee (decree 4/26 čl. 10 st. 7) against 45 KM a case (decision 7/26 čl. 8 st. 3)

**The decree.** Uredba o načinu osnivanja i utvrđivanju visine naknade za rad radnih tijela osnovanih od strane Vlade Srednjobosanskog kantona i
rukovodilaca kantonalnih organa državne službe (Službene novine Srednjobosanskog kantona 4/26), in force 19. 3. 2026 (čl. 16).
* čl. 3 item 1: "Stalna radna tijela Vlade …, kao što su: … komisije … koje osniva Vlada …, u skladu sa Zakonom o Vladi Srednjobosanskog kantona, radi …
  donošenja rješenja u upravnom postupku …, kao i radna tijela koja Vlada osniva u skladu s posebnim zakonima ili obavezama utvrđenim međunarodnim sporazumima."
* čl. 6: "Akt o osnivanju odnosno rješenje o imenovanju radnog tijela obavezno sadrži: … odredbu o pravu na naknadu za rad u skladu sa ovom Uredbom."
* čl. 10 st. 7: "Sekretarima stalnih radnih tijela, odnosno licima koja vrše poslove stručne i administrativno-tehničke poslove za potrebe radnog tijela
  pripada pravo na naknadu u visini od 50 % od visine naknade za člana radnog tijela."
* čl. 13 st. 2: "Ova Uredba ne primjenjuje se na utvrđivanje prava na naknade na ime učešća u radu radnih tijela koja se finansiraju od uplata fizičkih ili
  pravnih lica i članove Komisije za administrativna pitanja, Komisije za sigurnost i Ekonomsko-socijalnog vijeća Srednjobosanskog kantona."
* čl. 15: "Sve započete aktivnosti po radnim tijelima bit će okončane po propisima koji su bili na snazi do stupanja ove Uredbe."

**The decision.** Odluka o osnivanju Komisije za drugostepeno upravno rješavanje (7/26), in force 21. 5. 2026 (čl. 11).
* čl. 8 st. 2: "Predsjednik i članovi Komisije za rad u Komisiji imaju pravo na naknadu u neto iznosu od po 100 KM za svakog člana, po urađenom predmetu."
* čl. 8 st. 3: "Sekretar Komisije za rad u Komisiji ima pravo na naknadu u neto iznosu od 45 KM po urađenom predmetu."

**Priority (shared with BIH-2992 and 2993, which import this module).** Both are bylaws of one Government. The decision is later and about one commission; left at
that, it prevails (`settled_without_hierarchy`). It is here read as issued under the decree, whose norms get `outranks` (`docs/method/formalizing.md`, "A
bylaw against a bylaw issued under it"): the decree leaves the details of a body to a 'odluka o osnivanju radnog tijela' (čl. 4 st. 1) and wants its
fee clause 'u skladu sa ovom Uredbom' (čl. 6), and the decision names čl. 4 st. 4 and čl. 10 of the decree as its basis (preamble, in `meta.json`).
This is an inference: no text read in `corpus/` ranks a decree of this Government above its decisions.

**The pay law.** Zakon o platama i naknadama u organima vlasti (12/25) čl. 38 st. 2: "Propisom Vlade Kantona reguliraju se način i uslovi osnivanja komisija te način
ostvarivanja naknade, a tačan iznos, odnosno visinu naknade za rad svojim aktom utvrđuje Vlada Kantona … za svaku pojedinačnu komisiju." If that puts the amount in
the decision's hands whatever the decree says, the decree gives way (`settled_if_amount_left_to_the_act`). St. 1 and 2 speak of members; the sentence
says who sets the amount, not that the act setting it may depart from a decree it cites as its basis.

**Other choices.** The member's fee is a fact of the situation, in KM a case; the witness has the 100 KM of čl. 8 st. 2. The decree does not say 'neto'; half of a net fee is
read as a net fee. Čl. 10 st. 7 takes half of the member's fee whether that is paid by the month or by the case, so the result does not depend on the question
of BIH-2992: in a month with one completed case the member has 100 KM either way.
-/

namespace BihLaw.Findings.Bih2991

open BihLaw BihLaw.Patterns

/-! ## Shared by BIH-2991, 2992 and 2993 -/

def decreeAct : String :=
  "Uredba o načinu osnivanja i utvrđivanju visine naknade za rad radnih tijela osnovanih od strane Vlade Srednjobosanskog kantona i rukovodilaca kantonalnih organa državne službe"

def decisionAct : String := "Odluka o osnivanju Komisije za drugostepeno upravno rješavanje"

def decreeSrc (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .bylaw, act := decreeAct,
    gazette := "Službene novine Srednjobosanskog kantona 4/26", article }

def decisionSrc (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .bylaw, act := decisionAct,
    gazette := "Službene novine Srednjobosanskog kantona 7/26", article }

/-- A working body ('radno tijelo'). -/
structure Body where
  /-- A body of the Government (čl. 3 items 1 and 2), not of a ministry or service (item 3). -/
  ofGovernment : Bool
  /-- A permanent body ('stalno radno tijelo', čl. 3 item 1), not an occasional one (item 2). -/
  permanent : Bool
  /-- The Komisija za drugostepeno upravno rješavanje of the decision (čl. 1). -/
  isCommission : Bool
  /-- "finansiraju od uplata fizičkih ili pravnih lica" (čl. 13 st. 2). -/
  paidByPersons : Bool
  /-- One of the three bodies čl. 13 st. 2 names. -/
  namedExempt : Bool
  /-- The work began before the decree entered into force (čl. 15). -/
  begunBefore : Bool

/-- The Commission: a permanent body of the Government, paid from public funds (decision čl. 8 st. 4), on a case begun after the decree. -/
def commission : Body := ⟨true, true, true, false, false, false⟩

/-- Another permanent body of the Government: under the decree, not under the decision. -/
def otherBody : Body := { commission with isCommission := false }

/-- What takes a body out of the decree: čl. 13 st. 2 and čl. 15 (quoted above). -/
def decreeExceptions {S : Type} (body : S → Body) : List (Exception S) :=
  [{ source := decreeSrc "čl. 13 st. 2", holds := fun s => (body s).paidByPersons = true ∨ (body s).namedExempt = true },
   { source := decreeSrc "čl. 15", holds := fun s => (body s).begunBefore = true }]

theorem not_excepted {S : Type} {body : S → Body} {s : S} (h : body s = commission) :
    ∀ e ∈ decreeExceptions body, ¬ e.holds s := by
  intro e he hs
  simp only [decreeExceptions, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> simp [h, commission] at hs

/-- A norm of the decree: in force 19. 3. 2026 (čl. 16), above the decision issued under it (module doc, "Priority"). -/
def decreeNorm {S C : Type} (article : String) (scope : S → Prop) (exc : List (Exception S)) (d : Deontic S C) : Norm S C :=
  { source := decreeSrc article, enacted := 20260319, scope := scope, exceptions := exc,
    outranks := fun src => src.act = decisionAct, deontic := d }

/-- A norm of the decision: in force 21. 5. 2026, the day it was adopted (čl. 11). -/
def decisionNorm {S C : Type} (article : String) (scope : S → Prop) (d : Deontic S C) : Norm S C :=
  { source := decisionSrc article, enacted := 20260521, scope := scope, deontic := d }

/-- The decree's norm on the reading not taken: no priority over the decision. -/
def equalRank {S C : Type} (n : Norm S C) : Norm S C := { n with outranks := fun _ => False }

/-- The decree's norm giving way to the decision. -/
def givesWay {S C : Type} (n : Norm S C) : Norm S C := { n with yields := fun src => src.act = decisionAct }

section Shared

variable {S C : Type} {x y : String} {p q : S → Prop} {exc : List (Exception S)} {d e : Deontic S C}

/-- *Superior* points to the decree, *posterior* to the decision: nothing settles the pair unless the decree's rule is strictly narrower. -/
theorem unsettled_shared (h : ¬ MoreSpecific (decreeNorm x p exc d) (decisionNorm y q e)) :
    ¬ Settled (decisionNorm y q e) (decreeNorm x p exc d) ∧ ¬ Settled (decreeNorm x p exc d) (decisionNorm y q e) :=
  (unsettled_of_outranks (a := decreeNorm x p exc d) (b := decisionNorm y q e) rfl (fun h => h)
    (show 20260319 ≤ 20260521 by decide) h (fun h => h) (fun h => h)).symm

/-- Were the two bylaws equal, the later decision would prevail. -/
theorem settled_equalRank (h : ¬ MoreSpecific (decreeNorm x p exc d) (decisionNorm y q e)) :
    Settled (decisionNorm y q e) (equalRank (decreeNorm x p exc d)) := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, (by decide : decisionAct ≠ decreeAct), (by decide : 0 < 20260319), (by decide : 20260319 < 20260521)⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact h hp.2.2
  | posterior => exact absurd hp.2.2.2.2 (by decide : ¬ 20260521 < 20260319)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact Nat.lt_irrefl _ h
    · cases h
    · exact h
  | express =>
    rcases hp with h | ⟨h, _⟩ <;> exact h

/-- Were the decree to give way to the decision, the decision would prevail. -/
theorem settled_givesWay (h : ¬ MoreSpecific (decreeNorm x p exc d) (decisionNorm y q e)) :
    Settled (decisionNorm y q e) (givesWay (decreeNorm x p exc d)) := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact h hp.2.2
  | posterior => exact absurd hp.2.2.2.2 (by decide : ¬ 20260521 < 20260319)
  | superior => exact hp.2 rfl
  | express =>
    rcases hp with h | ⟨h, _⟩ <;> exact h

end Shared

/-! ## The secretary's fee -/

/-- One case a working body has completed, and its secretary to be paid for it. -/
structure Case where
  body : Body
  /-- The fee of one member for the case. -/
  memberFee : Qty .fening

/-- Decree čl. 10 st. 7 (quoted above). Conditions encoded: the secretary of a permanent working body ('stalnih radnih tijela'), with the exceptions of čl. 13
st. 2 and 15. The conduct is the fee paid for the case; compliant: half of the member's fee. -/
def half : Norm Case (Qty .fening) :=
  decreeNorm "čl. 10 st. 7" (fun s => s.body.permanent = true) (decreeExceptions Case.body) (.duty fun s c => 2 * c.val = s.memberFee.val)

/-- Decision čl. 8 st. 3 (quoted above). Condition encoded: the Commission's secretary, for a completed case. Compliant: 45 KM. -/
def fixed : Norm Case (Qty .fening) :=
  decisionNorm "čl. 8 st. 3" (fun s => s.body.isCommission = true) (exactly fun _ => km 45)

theorem half_not_narrower : ¬ MoreSpecific half fixed :=
  not_moreSpecific_of (t := ⟨otherBody, km 100⟩) rfl (fun h => Bool.noConfusion (show false = true from h))

/-- Whatever a member gets for the case, unless it is exactly 90 KM, the two fees differ. -/
theorem collide_unless_90 (f : Qty .fening) (h : f ≠ km 90) : Collide fixed half ⟨commission, f⟩ := by
  refine ⟨Norm.applies_of_no_exceptions rfl rfl, ⟨rfl, not_excepted rfl⟩, ?_⟩
  intro c hc
  obtain ⟨h1, h2⟩ := hc
  have h1' : c = km 45 := h1
  have h2' : 2 * c.val = f.val := h2
  subst h1'
  exact h (Qty.ext_iff'.2 h2'.symm)

/-- The witness: the Commission completes one case begun after the decree; a member gets 100 KM for it (decision čl. 8 st. 2). Its secretary is the
secretary of a permanent working body, so the decree gives 50 KM, and the secretary of this Commission, so the decision gives 45 KM. No one fee for the case
is both. The decision is later, but issued under the decree: no reconciling rule decides. -/
theorem conflict : GenuineConflict fixed half :=
  ⟨⟨commission, km 100⟩, collide_unless_90 _ (by decide), unsettled_shared half_not_narrower⟩

/-! ## The readings that remove the conflict -/

/-- Decree and decision as equals: the later decision prevails. -/
theorem settled_without_hierarchy : Settled fixed (equalRank half) := settled_equalRank half_not_narrower

/-- The pay law čl. 38 st. 2 read as leaving the amount to the decision whatever the decree says. -/
theorem settled_if_amount_left_to_the_act : Settled fixed (givesWay half) := settled_givesWay half_not_narrower

end BihLaw.Findings.Bih2991
