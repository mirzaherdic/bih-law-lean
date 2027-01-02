import BihLaw.Defeasible

/-!
# BIH-2769 (rejected): who sets the closed season for fish: the cantonal ministry (čl. 37 st. 1) or the Federal Ministry (čl. 37 st. 2)

FBiH Zakon o slatkovodnom ribarstvu (Službene novine Federacije BiH 64/04, 27/10, 10/25; no amendment touched čl. 37). Formalized in MH-1990.

* Čl. 37 st. 1: 'Radi zaštite riba i unapređenja ribarstva kantonalno ministarstvo ustanovljava lovostaj za sve ili pojedine vrste ribe na ribolovnom području ili na dijelovima ribolovnog područja, kao i zabranu lova riba koje nemaju
  propisanu veličinu.'
* Čl. 37 st. 2: 'Lovostaj i zabranu iz stava 1. ovog člana naređuje Federalno ministarstvo.'

**Why there is no conflict** (`not_genuine`): the two paragraphs ask for two acts. St. 1 has the canton establish the season ('ustanovljava'); st. 2 has the Federal Ministry order that same season ('naređuje'), and by its words 'iz stava 1.' it
starts from what the canton has established. Both bodies can do their part, so one course of conduct honours both paragraphs. The act has such a sequence elsewhere: the canton gives its opinion and the Federal Ministry its consent to the
fishing plans (čl. 10 st. 7).

An inference from two verbs and a reference, no clause: čl. 37 does not describe the procedure. Control: if each paragraph gave its body the whole decision, the two would name two deciders for one act and the conflict would be
genuine (`conflict_if_one_decision`). Not taken: unlike BIH-0267, where two articles use one verb ('donosi', 'donijeti') for one named act, the second paragraph here builds on the first.

What remains: the law does not say what holds when the canton has established a season and the Ministry has not ordered it.
-/

namespace BihLaw.Findings.Bih2769

inductive Ministry where
  | cantonal
  | federal
  deriving Repr, DecidableEq

/-- A closed season, or a ban on undersized fish, is to be laid down for a fishing area or a part of one. -/
structure Need where
  /-- for a fishing area of a canton or a part of it -/
  fishingArea : Bool
  deriving Repr

/-- How it is laid down: who establishes it, and who orders it. -/
structure Course where
  establishes : Ministry
  orders : Ministry
  deriving Repr, DecidableEq

def zsr (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o slatkovodnom ribarstvu",
    gazette := "Službene novine Federacije BiH 64/04, 27/10, 10/25", article }

/-- Čl. 37 st. 1 (quoted above). Compliant: the cantonal ministry establishes the season. -/
def cantonEstablishes : Norm Need Course :=
  { source := zsr "čl. 37 st. 1"
    enacted := 20041128
    scope := fun s => s.fishingArea = true
    deontic := .duty fun _ c => c.establishes = .cantonal }

/-- Čl. 37 st. 2 (quoted above). Compliant: the Federal Ministry orders the season of st. 1. -/
def federationOrders : Norm Need Course :=
  { source := zsr "čl. 37 st. 2"
    enacted := 20041128
    scope := fun s => s.fishingArea = true
    deontic := .duty fun _ c => c.orders = .federal }

/-- The canton establishes the season and the Federal Ministry orders it: both paragraphs are kept. -/
theorem no_collision (s : Need) : ¬ Collide cantonEstablishes federationOrders s :=
  fun ⟨_, _, h⟩ => h ⟨.cantonal, .federal⟩ ⟨rfl, rfl⟩

theorem not_genuine : ¬ GenuineConflict cantonEstablishes federationOrders :=
  fun ⟨s, h⟩ => no_collision s h.1

/-! ## Control: one decision -/

/-- St. 1, were it to give the cantonal ministry the whole decision. -/
def cantonDecides : Norm Need Ministry :=
  { source := zsr "čl. 37 st. 1", enacted := 20041128, scope := fun s => s.fishingArea = true,
    deontic := .duty fun _ m => m = .cantonal }

/-- St. 2, were it to give the Federal Ministry the whole decision. -/
def federationDecides : Norm Need Ministry :=
  { source := zsr "čl. 37 st. 2", enacted := 20041128, scope := fun s => s.fishingArea = true,
    deontic := .duty fun _ m => m = .federal }

theorem conflict_if_one_decision : GenuineConflict cantonDecides federationDecides :=
  ⟨⟨true⟩, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
      fun _ ⟨h₁, h₂⟩ => Ministry.noConfusion (h₁.symm.trans h₂)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih2769
