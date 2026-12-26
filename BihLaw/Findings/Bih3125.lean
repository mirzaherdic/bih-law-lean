import BihLaw.Defeasible

/-!
# BIH-3125: a child born in the Federation with one parent a citizen of Republika Srpska and the other a foreigner: citizenship of Republika Srpska only if reported before the age of 23 (Zakon o državljanstvu RS čl. 7 st. 1) vs by descent without a report (Zakon o državljanstvu BiH čl. 28 st. 1)

Formalized in MH-2164. "SL": Zakon o državljanstvu Bosne i Hercegovine (official consolidated text, Službeni glasnik BiH 22/16). "RL": Zakon o
državljanstvu Republike Srpske (Službeni glasnik Republike Srpske 59/14).

* SL čl. 6 tač. b: a child 'čiji je jedan roditelj bio državljanin Bosne i Hercegovine u vrijeme rođenja djeteta i dijete je rođeno na teritoriji Bosne i Hercegovine'
  acquires the citizenship of BiH by descent. For a birth abroad, tač. c (otherwise without citizenship) or d (reported before the age of 23).
* SL čl. 28 st. 1: 'Dijete koje državljanstvo BiH stiče porijeklom … stiče državljanstvo entiteta roditelja … koji posjeduje državljanstvo BiH.' Čl. 25: persons who are citizens
  under čl. 6 'već imaju državljanstvo jednog od entiteta'.
* RL čl. 7 st. 1: 'Dijete rođeno u Federaciji Bosne i Hercegovine ili inostranstvu čiji jedan roditelj u trenutku rođenja djeteta ima državljanstvo Republike Srpske, a čiji drugi
  roditelj nema državljanstvo Republike Srpske, odnosno Federacije Bosne i Hercegovine, stiče državljanstvo Republike Srpske ako do navršene 23 godine života bude prijavljeno radi
  upisa kao državljanin Republike Srpske nadležnom organu Republike Srpske, odnosno diplomatsko-konzularnom predstavništvu Bosne i Hercegovine u inostranstvu.'
* RL čl. 6: descent without a report, for two parents of Republika Srpska (tač. a), a birth in Republika Srpska (tač. b), or a birth abroad of a child otherwise without
  citizenship (tač. v). None covers a birth in the Federation, and no other ground of čl. 5 does.

**Is the report a condition?** RL says 'stiče … ako … bude prijavljeno' and sets an age after which it is too late; čl. 6 tač. b gives the same parents' child born in Republika
Srpska the citizenship without a report. The other reading: every entry needs someone to report the child, the citizenship once reported counts from birth (čl. 7 st. 2) and is entered without a
ruling (čl. 36 st. 2), so the report is only the way to the register. Then nothing collides: `no_collision_if_report_is_procedure`. The age limit speaks against it.
For a birth abroad SL asks for a report too, and the two laws agree: `no_collision_abroad`. Twin: BIH-2333 (FBiH law).

**Priority.** Different legal orders, and no clause by which a rule of RL gives way. SL čl. 1 st. 2 ('Zakoni o državljanstvu koje donose entiteti moraju biti u
skladu sa Ustavom Bosne i Hercegovine i ovim zakonom') says what the entity law must be; it does not settle the clash.
-/

namespace BihLaw.Findings.Bih3125

inductive Place where
  | federation
  | republikaSrpska
  | brcko
  | abroad
  deriving DecidableEq, Repr

inductive Citizenship where
  | federation
  | republikaSrpska
  /-- Not a citizen of BiH. -/
  | foreign
  deriving DecidableEq, Repr

/-- A child born after the Constitution of BiH entered into force, with the citizenship of each parent on the day of birth. -/
structure Child where
  bornIn : Place
  parent : Citizenship
  otherParent : Citizenship
  /-- Born abroad, the child would have no citizenship without that of BiH. -/
  otherwiseStateless : Bool
  /-- Reported before the age of 23 for entry as a citizen, to an authority of Republika Srpska or a mission of BiH. -/
  reported : Bool
  deriving Repr

/-- `true`: the child has the citizenship of Republika Srpska and is treated and entered so. -/
abbrev HasRS := Bool

/-- State law on citizenship ("SL"). -/
def stateSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)",
    article := article }

/-- RS law on citizenship ("RL"). -/
def rsSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 59/14", article := article }

/-- SL čl. 28 st. 1 with čl. 6 tač. b, c, d (quoted above). Conditions: one parent a citizen of BiH and of Republika Srpska, the other a foreigner; born in BiH, or abroad and
otherwise stateless or reported. Compliant: the child has the citizenship of Republika Srpska. -/
def stateNorm : Norm Child HasRS :=
  { source := stateSource "čl. 28 st. 1, čl. 6 tač. b"
    scope := fun s => s.parent = .republikaSrpska ∧ s.otherParent = .foreign ∧
      (s.bornIn ≠ .abroad ∨ s.otherwiseStateless = true ∨ s.reported = true)
    deontic := .duty fun _ c => c = true }

/-- RL čl. 7 st. 1 (quoted above), with `condition` what the citizenship depends on. Conditions: born in the Federation or abroad; one parent a citizen of Republika Srpska, the
other of neither entity. Compliant: the child has the citizenship exactly when the condition is met, or čl. 6 tač. v gives it. -/
def rsRule (condition : Child → Prop) : Norm Child HasRS :=
  { source := rsSource "čl. 7 st. 1"
    scope := fun s => (s.bornIn = .federation ∨ s.bornIn = .abroad) ∧ s.parent = .republikaSrpska ∧ s.otherParent = .foreign
    deontic := .duty fun s c => c = true ↔ condition s ∨ (s.bornIn = .abroad ∧ s.otherwiseStateless = true) }

/-- The reading taken: the report is a condition. -/
def rsNorm : Norm Child HasRS := rsRule fun s => s.reported = true

def witness : Child :=
  { bornIn := .federation, parent := .republikaSrpska, otherParent := .foreign, otherwiseStateless := false, reported := false }

/-- The witness in words: a child is born in Tuzla; the mother is a citizen of Republika Srpska, the father of Serbia. Nobody reports it to an authority of Republika
Srpska. By SL it is a citizen of Republika Srpska from birth; by RL it is not. -/
theorem conflict : GenuineConflict stateNorm rsNorm :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl fun h => Place.noConfusion h⟩, Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, rfl⟩, by
      intro c ⟨h1, h2⟩
      have h := h2.1 h1
      simp [witness] at h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- Control: once the child is reported in time, both laws give the same. -/
theorem no_collision_if_reported (s : Child) (h : s.reported = true) : ¬ Collide stateNorm rsNorm s :=
  fun hc => hc.2.2 true ⟨rfl, fun _ => Or.inl h, fun _ => rfl⟩

/-- Control: for a birth abroad the two laws agree. -/
theorem no_collision_abroad (s : Child) (h : s.bornIn = .abroad) : ¬ Collide stateNorm rsNorm s := by
  intro ⟨ha, _, hc⟩
  refine hc true ⟨rfl, fun _ => ?_, fun _ => rfl⟩
  rcases ha.1.2.2 with hb | hb | hb
  · exact absurd h hb
  · exact Or.inr ⟨h, hb⟩
  · exact Or.inl hb

/-- Control, the reading not taken: if the report is only the way to the register, nothing collides. -/
theorem no_collision_if_report_is_procedure (s : Child) : ¬ Collide stateNorm (rsRule fun _ => True) s :=
  fun hc => hc.2.2 true ⟨rfl, fun _ => Or.inl trivial, fun _ => rfl⟩

end BihLaw.Findings.Bih3125
