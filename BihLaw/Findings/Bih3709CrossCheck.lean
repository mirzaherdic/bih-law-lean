import BihLaw.Defeasible

/-!
# BIH-3709, cross-check (MH-2541)

Porodični zakon Brčko distrikta BiH (Službeni glasnik Brčko distrikta BiH 23/07): who arranges the contacts of a child
with the parent it does not live with. Čl. 128 st. 1 gives it to the guardianship authority, čl. 249 st. 2 (with čl. 256
st. 1 and čl. 278) to the court.

Written from the articles alone, before the first module was opened.
-/

namespace BihLaw.Findings.Bih3709CrossCheck

structure Case where
  /-- The child lives with the parent whose contacts are to be arranged (e.g. the family still shares a home when the
  divorce suit is filed). -/
  livesWithParent : Bool
  /-- A lawsuit is before the court about the way the child keeps contact with that parent, alone or joined to a marital
  or parentage dispute (čl. 249 st. 2). -/
  contactSuit : Bool

/-- Which bodies lay down the contacts. -/
structure Conduct where
  authority : Bool
  court : Bool

def src (article : String) : Source where
  jurisdiction := .brcko
  rank := .law
  act := "Porodični zakon Brčko distrikta Bosne i Hercegovine"
  gazette := "Službeni glasnik Brčko distrikta BiH 23/07"
  article := article

/-- čl. 128 st. 1: 'Održavanje ličnih odnosa i neposrednih kontakata djeteta s roditeljem s kojim ne živi će urediti
Organ starateljstva.' No condition on a dispute or its absence: st. 2 has the authority respect an agreement of the
parents, so it also decides without one, and čl. 124 st. 3 gives it a neighbouring dispute of the parents.
The task is read as exclusive: a court must declare that it has no jurisdiction where another authority decides (law on
civil procedure 28/18, 6/21 čl. 16 st. 1 and 2). -/
def authorityArranges : Norm Case Conduct where
  source := src "čl. 128 st. 1"
  scope := fun s => s.livesWithParent = false
  deontic := .duty fun _ c => c.authority = true ∧ c.court = false

/-- čl. 249 st. 2: 'Sporovi iz odnosa roditelja i djece su … sporovi o tome s kojim će roditeljem dijete živjeti, načinu
održavanja ličnih odnosa i neposrednih kontakata djeteta s drugim roditeljem … bez obzira na to da li se rješava
samostalno ili zajedno s bračnim sporovima'; čl. 256 st. 1: 'Kada se u postupku pred sudom odlučuje o … ličnim odnosima i
neposrednim kontaktima djeteta s roditeljem s kojim ne živi … sud poziva Organ starateljstva da učestvuje'; čl. 278: the
court may accept the parents' agreement on contacts. The court may not refuse a claim within its jurisdiction (law on
civil procedure čl. 2 st. 2), and the authority only takes part. -/
def courtDecides : Norm Case Conduct where
  source := src "čl. 249 st. 2"
  scope := fun s => s.contactSuit = true
  deontic := .duty fun _ c => c.court = true ∧ c.authority = false

/-- A child lives with the mother; the father sues to have his contacts with the child laid down. -/
def witness : Case where
  livesWithParent := false
  contactSuit := true

theorem unsettled :
    ¬ Settled authorityArranges courtDecides ∧ ¬ Settled courtDecides authorityArranges :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { livesWithParent := false, contactSuit := false }) rfl
      (by simp [courtDecides]))
    (not_moreSpecific_of (t := { livesWithParent := true, contactSuit := true }) rfl
      (by simp [authorityArranges]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness child does not live with the father, so čl. 128 st. 1 has the guardianship authority arrange the
contacts; the father's lawsuit is one of čl. 249 st. 2, so the court decides on them. The conditions cross: čl. 128 also
covers a child about whom nobody sues, čl. 249 also a dispute begun while the family still lives together. -/
theorem conflict : GenuineConflict authorityArranges courtDecides := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, unsettled⟩
  · exact Norm.applies_of_no_exceptions rfl rfl
  · exact Norm.applies_of_no_exceptions rfl rfl
  · intro c ⟨h1, h2⟩
    have := h1.2.symm.trans h2.1
    cases this

/-- Čl. 128 st. 1 on the reading that 's kojim ne živi' also means the parent the child will not live with once the
dispute is decided, as the same words do in čl. 256 st. 1. -/
def authorityArrangesWide : Norm Case Conduct :=
  { authorityArranges with scope := fun s => s.livesWithParent = false ∨ s.contactSuit = true }

/-- Control: on that reading every lawsuit on contacts is a case of čl. 128, so the rule for the lawsuit is the special one
and prevails: the authority would arrange contacts only where nobody sues. -/
theorem settled_if_wide : Settled courtDecides authorityArrangesWide :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => Or.inr h, { livesWithParent := false, contactSuit := false }, Or.inl rfl,
      by simp [courtDecides]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The two tasks without exclusivity: each body lays down the contacts, whatever the other does. -/
def authorityAlso : Norm Case Conduct :=
  { authorityArranges with deontic := .duty fun _ c => c.authority = true }

def courtAlso : Norm Case Conduct :=
  { courtDecides with deontic := .duty fun _ c => c.court = true }

/-- Control: if both bodies could decide on the same contacts, nothing would collide. -/
theorem no_collision_if_not_exclusive (s : Case) : ¬ Collide authorityAlso courtAlso s :=
  fun h => h.2.2 ⟨true, true⟩ ⟨rfl, rfl⟩

end BihLaw.Findings.Bih3709CrossCheck
