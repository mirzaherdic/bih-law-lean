import BihLaw.Defeasible

/-!
# BIH-3465: cross-check (MH-2571)

Second formalization, written from the claim and the articles in `corpus/` without the first one. Vital national
interests in the Assembly of Unsko-sanski kanton: the canton's constitution (čl. V.A.14) also counts any other question that two
thirds of one people's club consider such; the list of the Constitution of the Federation (čl. IV.A.17a), which čl. V.7a
tač. 1 makes the list of the cantons, lost that clause with Amendment CXVI.

Conduct: how a question before the Assembly is decided under the procedure for vital interests (čl. V.A.15, V.A.16; FBiH
čl. V.7a, V.7b): whether the clubs vote separately, and whether the question is held to be on the list. The last is what the
chair and deputies decide within seven days and, in the end, the Constitutional Court of the Federation.
-/

namespace BihLaw.Findings.Bih3465CrossCheck

/-- A question on which it must be decided whether it is on the list. -/
structure Situation where
  /-- It is before the Assembly of Unsko-sanski kanton. -/
  cantonAssembly : Bool
  /-- It is before the assembly of some canton of the Federation. -/
  someCantonAssembly : Bool
  /-- Day of the decision, `YYYYMMDD`. -/
  decidedOn : Nat
  /-- Members of one constituent people's club in that assembly. -/
  clubMembers : Nat
  /-- Those of them who consider the question one of vital national interest. -/
  clubFor : Nat

structure Decision where
  clubsVoteSeparately : Bool
  onList : Bool

/-- '2/3 jednog od klubova'; a club exists only with a member. -/
def TwoThirds (s : Situation) : Prop := 0 < s.clubMembers ∧ 2 * s.clubMembers ≤ 3 * s.clubFor

def courtSource : Source := {
    jurisdiction := .canton "Unsko-sanski"
    rank := .constitution
    act := "Ustav Unsko-sanskog kantona"
    gazette := "Službeni glasnik Unsko-sanskog kantona 1/04 (prečišćeni tekst; Sl. list 1/95, 2/97, Sl. glasnik 9/99, 5/00, 3/03, 11/03), 11/04"
    article := "čl. V.A.16 st. 2" }

/-- The question concerns one of the items both lists name. An open term since the comparison: the blind version had it as plain facts,
which hid that only the Constitutional Court of the Federation determines it. -/
def named : OpenTerm Situation where
  term := "da li se dati zakon, propis ili akt odnosi na vitalni interes konstitutivnog naroda"
  source := courtSource
  decidedBy := "the Constitutional Court of the Federation of BiH"
  why := "whether an act touches an interest as wide as 'identitet jednog konstitutivnog naroda' is weighed in each case"

/-- The same for 'organizacija organa javne vlasti', which only the federal list names. -/
def organisation : OpenTerm Situation := { named with term := "organizacija organa javne vlasti" }

/-- The items named in čl. V.A.14, without the last clause. -/
def CantonItems (s : Situation) : Prop := named.Holds s

/-- The items of FBiH čl. IV.A.17a after Amendment CXVI: they end with 'sistem javnog informisanja'. -/
def FederalItems (s : Situation) : Prop := named.Holds s ∨ organisation.Holds s

/-- USK čl. V.A.14: 'Lista vitalnih nacionalnih interesa koji se štite u Kantonu … definisana je na sljedeći način: … sistem javnog
informisanja i druga pitanja koja bi se tretirala kao pitanja od vitalnog nacionalnog interesa, ukoliko tako smatra 2/3 jednog od
klubova delegata konstitutivnih naroda u Skupštini Kantona.'
The article also calls the list identical to the federal one: see `no_collision_if_reference_governs`. Scope: every question before the Assembly. No clause gives way to the federal list. -/
def canton : Norm Situation Decision where
  source := {
    jurisdiction := .canton "Unsko-sanski"
    rank := .constitution
    act := "Ustav Unsko-sanskog kantona"
    gazette := "Službeni glasnik Unsko-sanskog kantona 1/04 (prečišćeni tekst; Sl. list 1/95, 2/97, Sl. glasnik 9/99, 5/00, 3/03, 11/03), 11/04"
    article := "čl. V.A.14" }
  scope s := s.cantonAssembly = true
  deontic := .duty fun s c => c.onList = true ↔ CantonItems s ∨ TwoThirds s

/-- FBiH čl. V.7a tač. 1: 'Lista vitalnih nacionalnih interesa koji se štite u kantonima identična je listi sadržanoj u
članu IV.5.17.a. ovog ustava'; tač. 2 decides by 'listu vitalnih interesa utvrđenih u članu IV.5.17. a.'. Amendment CXVI:
the text after 'sistem javnog informisanja', 'i druga pitanja koja bi se tretirala kao pitanja od vitalnog nacionalnog interesa,
ukoliko tako smatra 2/3 jednog od klubova …', 'briše se'. The list is identical to the one that article holds, so to its text
in force; the Decision came into force on publication, 5. 10. 2022. -/
def federation : Norm Situation Decision where
  source := {
    jurisdiction := .fbih
    rank := .constitution
    act := "Ustav Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 18/03, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08; 79/22, 80/22"
    article := "čl. V.7a tač. 1; čl. IV.A.17a (Amandman CXVI)" }
  enacted := 20221005
  scope s := (s.cantonAssembly = true ∨ s.someCantonAssembly = true) ∧ 20221005 ≤ s.decidedOn
  deontic := .duty fun s c => c.onList = true ↔ FederalItems s

/-- In 2026 a law, say on communal services, is before the Assembly; four of the six members of one club consider
it a question of vital national interest. -/
def witness : Situation where
  cantonAssembly := true
  someCantonAssembly := true
  decidedOn := 20260601
  clubMembers := 6
  clubFor := 4

theorem collide (hn : ¬ FederalItems witness) : Collide canton federation witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl rfl,
    Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, by decide⟩, ?_⟩
  intro c ⟨hc, hf⟩
  exact hn (hf.1 (hc.2 (Or.inr ⟨by decide, by decide⟩)))

/-- If the Court finds that it touches no named item, the witness question is on the canton's list because two thirds of a club say so, and on no item of the federal list. The
two constitutions are of different legal orders and neither yields. The order that cantonal constitutions conform to the federal
one (FBiH čl. V.4; canton čl. IX.1) makes the cantonal clause unlawful; it is no clause by which that text gives way. -/
theorem conflict (hn : ¬ FederalItems witness) : GenuineConflict canton federation :=
  ⟨witness, collide hn, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: without two thirds of a club, a question outside every item is decided alike. -/
theorem no_collision_without_club (s : Situation) (hc : ¬ TwoThirds s)
    (hi : CantonItems s ↔ FederalItems s) : ¬ Collide canton federation s := by
  intro h
  by_cases hf : FederalItems s
  · exact h.2.2 ⟨true, true⟩ ⟨⟨fun _ => Or.inl (hi.2 hf), fun _ => rfl⟩, ⟨fun _ => hf, fun _ => rfl⟩⟩
  · exact h.2.2 ⟨true, false⟩ ⟨⟨fun e => Bool.noConfusion e, fun e => e.elim (fun e => absurd (hi.1 e) hf) (fun e => absurd e hc)⟩,
      ⟨fun e => Bool.noConfusion e, fun e => absurd e hf⟩⟩

/-- Control: the federal rule before Amendment CXVI (or with the reference read as fixed to the text of 2002). -/
def federationBefore : Norm Situation Decision :=
  { federation with deontic := .duty fun s c => c.onList = true ↔ FederalItems s ∨ TwoThirds s }

theorem no_collision_before : ¬ Collide canton federationBefore witness := by
  intro h
  have ht : TwoThirds witness := ⟨by decide, by decide⟩
  exact h.2.2 ⟨true, true⟩ ⟨⟨fun _ => Or.inr ht, fun _ => rfl⟩, ⟨fun _ => Or.inr ht, fun _ => rfl⟩⟩

/-- Control: if the clause only let the club open the separate vote and left the list itself alone, nothing would collide. The
text puts it into the list ('druga pitanja koja bi se tretirala kao pitanja od vitalnog nacionalnog interesa'). -/
def cantonOpensVoteOnly : Norm Situation Decision :=
  { canton with deontic := .duty fun s c => TwoThirds s → c.clubsVoteSeparately = true }

theorem no_collision_if_only_opens_vote : ∀ s, ¬ Collide cantonOpensVoteOnly federation s := by
  intro s h
  by_cases hf : FederalItems s
  · exact h.2.2 ⟨true, true⟩ ⟨fun _ => rfl, ⟨fun _ => hf, fun _ => rfl⟩⟩
  · exact h.2.2 ⟨true, false⟩ ⟨fun _ => rfl, ⟨fun e => Bool.noConfusion e, fun e => absurd e hf⟩⟩

/-- Control: if the opening words 'identična je listi sadržanoj u članu IV.5. 17a. Ustava Fedracije' governed as a
reference to the federal list as it now stands, and the enumeration after them only repeated it, nothing would collide.
The article goes on 'i definisana je na sljedeći način' and writes out its own list, which this module takes as its rule. -/
def cantonByReference : Norm Situation Decision :=
  { canton with deontic := .duty fun s c => c.onList = true ↔ FederalItems s }

theorem no_collision_if_reference_governs : ∀ s, ¬ Collide cantonByReference federation s := by
  intro s h
  by_cases hf : FederalItems s
  · exact h.2.2 ⟨true, true⟩ ⟨⟨fun _ => hf, fun _ => rfl⟩, ⟨fun _ => hf, fun _ => rfl⟩⟩
  · exact h.2.2 ⟨true, false⟩ ⟨⟨fun e => Bool.noConfusion e, fun e => absurd e hf⟩, ⟨fun e => Bool.noConfusion e, fun e => absurd e hf⟩⟩

end BihLaw.Findings.Bih3465CrossCheck
