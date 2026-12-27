import BihLaw.Defeasible

/-!
# BIH-3809, second formalization (MH-2566)

Written from the claim and the articles alone (docs/method/cross-check.md), without the first module or the finding's explanation.

State law čl. 30 st. 1: a citizen registered in Brčko with the citizenship of an entity stays its citizen "osim ako na svoj zahtjev ne
promijeni svoje entitetsko državljanstvo", whatever the age. Brčko law čl. 6 st. 4: a child whose entity citizenship was fixed under st. 2
or 3 "može promijeniti svoje entitetsko državljanstvo kada napuni 18 godina života".

* **"može … kada napuni 18"** is read as "not before": the District law gives every resident the change in čl. 4, so st. 4 would add nothing
  if a child could change earlier. The other reading: `no_conflict_if_only_permission`.
* **A minor's own request.** The state clause has no age. A minor acts through the legal representative (Brčko Zakon o upravnom postupku
  čl. 39 st. 2), so a request in the child's name is the child's request. If only adults can use čl. 30, nothing collides:
  `no_conflict_if_adults_only`. Where the state law wants an age it writes it (čl. 8, 9, 19).

**Priority.** The norms are of two legal orders, so *specialis* and *posterior* do not reach. The Brčko law must agree with the state law
(its čl. 1 st. 3: "Ovaj zakon mora biti u skladu sa Zakonom o državljanstvu Bosne i Hercegovine i zakonima o državljanstvu entiteta"; Statut
čl. 1 st. 4: "Zakoni i odluke svih vlasti Distrikta moraju biti u skladu s važećim zakonima i odlukama institucija Bosne i Hercegovine").
That is an order to whoever makes the District's laws, no clause 'ako nije drugačije određeno': it puts the state norm above
(`outranks`) and does not settle the pair.
-/

namespace BihLaw.Findings.Bih3809CrossCheck

def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)"
    article }

def brckoLaw (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Zakon Brčko distrikta Bosne i Hercegovine o izboru i promjeni entitetskog državljanstva"
    gazette := "Službeni glasnik Brčko distrikta BiH 32/09"
    article }

/-- The two entities (state law čl. 2 st. 1). -/
inductive Entitet where
  | federacija
  | republikaSrpska
  deriving Repr, DecidableEq

/-- How a child came to its entity citizenship. -/
inductive Sticanje where
  /-- one parent with the citizenship of BiH, or both of one entity (čl. 6 st. 1) -/
  | odRoditelja
  /-- by agreement of parents or adopters with different entity citizenships (čl. 6 st. 2) -/
  | poDogovoru
  /-- without an agreement, by the first entry or application (čl. 6 st. 3) -/
  | prviUpis
  /-- otherwise: choice, naturalisation, a move -/
  | drugo
  deriving Repr, DecidableEq

structure Situation where
  /-- A citizen of BiH; one who has lost that citizenship is outside both norms (čl. 6 st. 4, end). -/
  drzavljaninBiH : Bool
  /-- Registered residence in Brčko District (with the citizenship: "stanovnik Distrikta", Statut čl. 11). -/
  prebivalisteUDistriktu : Bool
  /-- The entity citizenship held; `none`: not declared. -/
  entitetsko : Option Entitet
  sticanje : Sticanje
  /-- Age in completed years. -/
  godine : Nat
  deriving Repr, DecidableEq

inductive Conduct where
  /-- changes entity citizenship on the person's request, a minor's made by the legal representative -/
  | mijenja
  | ostaje
  deriving Repr, DecidableEq

/-- State law čl. 30 st. 1: "Državljanin Bosne i Hercegovine koji ima prijavljeno prebivalište u Brčko Distriktu Bosne i Hercegovine, a koji
ima državljanstvo jednog od entiteta, ostaje državljanin tog entiteta, osim ako na svoj zahtjev ne promijeni svoje entitetsko
državljanstvo." -/
def mayChange : Norm Situation Conduct :=
  { source := stateLaw "čl. 30 st. 1"
    scope := fun s => s.drzavljaninBiH = true ∧ s.prebivalisteUDistriktu = true ∧ s.entitetsko ≠ none
    outranks := fun src => src.jurisdiction = .brcko ∧ src.rank = .law
    deontic := .permission fun _ _ => True }

/-- Brčko law čl. 6 st. 4: "Dijete iz stava 2 i stava 3 ovog člana može promijeniti svoje entitetsko državljanstvo kada napuni 18 godina
života, osim u slučaju da je u međuvremenu izgubilo državljanstvo BiH u skladu s odgovarajućim zakonima BiH." Before 18 there is no
change. The exception takes only the right of the adult who lost the citizenship of BiH. -/
def notBefore18 : Norm Situation Conduct :=
  { source := brckoLaw "čl. 6 st. 4"
    scope := fun s => s.drzavljaninBiH = true ∧ s.prebivalisteUDistriktu = true ∧ s.entitetsko ≠ none ∧
      (s.sticanje = .poDogovoru ∨ s.sticanje = .prviUpis) ∧ s.godine < 18
    deontic := .duty fun _ c => c ≠ .mijenja }

/-- A person of 16 registered in Brčko, a citizen of the Federation by the parents' agreement, asks for the citizenship of the Republika
Srpska. -/
def witness : Situation :=
  { drzavljaninBiH := true, prebivalisteUDistriktu := true, entitetsko := some .federacija, sticanje := .poDogovoru, godine := 16 }

theorem mayChange_witness : mayChange.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩

theorem notBefore18_witness : notBefore18.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, Or.inl rfl, by decide⟩

theorem clash : Deontic.Clash mayChange.deontic notBefore18.deontic witness :=
  ⟨.mijenja, trivial, fun h => h rfl⟩

/-- **The conflict.** The person in `witness` is a citizen of BiH registered in Brčko with the citizenship of an entity, so the state law
lets it be changed on request; the Brčko law does not before the age of 18. -/
theorem conflict : GenuineConflict mayChange notBefore18 :=
  ⟨witness, ⟨mayChange_witness, notBefore18_witness, clash⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The state norm is the one to apply where they collide; that does not cure the District's norm. -/
theorem state_prevails : Prevails mayChange notBefore18 witness := by
  refine ⟨mayChange_witness, notBefore18_witness, ⟨.superior, Or.inr (Or.inr ⟨rfl, rfl⟩), fun h => h⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact nomatch (h.1 : Jurisdiction.brcko = .state)
  | posterior => exact nomatch (h.1 : Jurisdiction.brcko = .state)
  | superior =>
    rcases h.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact nomatch (h : Jurisdiction.brcko = .state)
    · exact nomatch (h : Jurisdiction.brcko = .state)
    · exact h
  | express =>
    cases h with
    | inl h => exact h
    | inr h => exact h.1

/-- Control: from 18 on, and for a child with the citizenship of st. 1, nothing collides. -/
theorem no_collision_otherwise (s : Situation) (h : 18 ≤ s.godine ∨ s.sticanje = .odRoditelja) : ¬ Collide mayChange notBefore18 s := by
  intro hc
  have ha : s.godine < 18 := hc.2.1.1.2.2.2.2
  have hs := hc.2.1.1.2.2.2.1
  cases h with
  | inl h => omega
  | inr h => rw [h] at hs; cases hs <;> contradiction

/-- Control, a reading not taken: if only adults can make the request of čl. 30, nothing collides. -/
theorem no_conflict_if_adults_only :
    ¬ GenuineConflict { mayChange with scope := fun s => mayChange.scope s ∧ 18 ≤ s.godine } notBefore18 := by
  intro ⟨s, ⟨ha, hb, _⟩, _⟩
  have h1 : 18 ≤ s.godine := ha.1.2
  have h2 : s.godine < 18 := hb.1.2.2.2.2
  omega

/-- Control, a reading not taken: if čl. 6 st. 4 only allows the change at 18 and forbids nothing before, nothing collides. -/
theorem no_conflict_if_only_permission :
    ¬ GenuineConflict mayChange { notBefore18 with deontic := .permission fun s c => 18 ≤ s.godine ∧ c = .mijenja } :=
  fun ⟨_, ⟨_, _, hc⟩, _⟩ => hc

/-! ## Added in the comparison with the first module (MH-2566) -/

/-- Control, a reading not taken: if čl. 30 st. 1 leaves the conditions of the change to other laws (the open reading of BIH-3805 and
BIH-3138), it allows none to a child of čl. 6 st. 2 or 3 under 18, and nothing collides. -/
theorem no_conflict_if_conditions_left_open :
    ¬ GenuineConflict { mayChange with scope := fun s => mayChange.scope s ∧ ¬ notBefore18.scope s } notBefore18 :=
  fun ⟨_, ⟨ha, hb, _⟩, _⟩ => ha.1.2 hb.1

end BihLaw.Findings.Bih3809CrossCheck
