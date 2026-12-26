import BihLaw.Defeasible

/-!
# BIH-3151, second formalization (MH-2396)

Written from the claim and the articles alone. Zakon o državljanstvu Republike Srpske čl. 11 st. 1 tač. e drops the
condition that no criminal proceedings are pending where its proof cannot reasonably be asked for; the rulebook on
evidence, čl. 4, has the proof obtained in the country of origin and in BiH, and exempts only stateless persons and refugees.
-/

namespace BihLaw.Findings.Bih3151CrossCheck

/-- The ground of the request (Zakon o državljanstvu Republike Srpske). -/
inductive Ground where
  /-- Čl. 11. -/
  | naturalisation
  /-- Čl. 13: returned emigrants, their descendants and spouses, "uz ispunjavanje uslova iz člana 11." -/
  | emigrant
  /-- Čl. 28: acquisition again, on the conditions of čl. 11 but for st. 1 t. a) and b). -/
  | again
  /-- Čl. 17: special interest, without the conditions of čl. 11 t. a), b) and đ) only. -/
  | specialInterest
  /-- Čl. 16: a stateless person or refugee. -/
  | statelessOrRefugee
  /-- Čl. 12: the spouse of a citizen, whose conditions are listed there and are not those of čl. 11. -/
  | spouse
  deriving Repr, DecidableEq

def law (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 59/14", article := article }

def rulebook (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw
    act := "Правилник о начину прибављања доказа у поступку за стицање држављанства Републике Српске прирођењем и олакшаним прирођењем"
    gazette := "Službeni glasnik Republike Srpske 86/14", article := article }

/-- The requests decided on the condition of tač. e. Čl. 16 waives other points only, so it stays in. -/
def Ground.NeedsTacE : Ground → Prop
  | .spouse => False
  | _ => True

structure Situation where
  ground : Ground
  /-- War or another extraordinary state in the country of origin, so that no authority there issues the proof. -/
  originInaccessible : Bool
  deriving Repr, DecidableEq

/-- What the file holds on pending criminal proceedings. -/
structure File where
  originProof : Bool
  bihProof : Bool
  deriving Repr, DecidableEq

/-- "osim ako se dokaz o ispunjavanju ovog uslova ne može razumno zahtijevati", for the proof from the country of
origin. -/
def notReasonable : OpenTerm Situation :=
  { term := "ne može razumno zahtijevati"
    source := law "čl. 11 st. 1 tač. e"
    decidedBy := "Ministarstvo uprave i lokalne samouprave Republike Srpske (čl. 31 st. 1)"
    why := "The law does not say when a proof cannot reasonably be asked for." }

/-- Čl. 11 st. 1 tač. e: "da se protiv njega ne vodi krivični postupak, osim ako se dokaz o ispunjavanju ovog uslova ne
može razumno zahtijevati". Where that is so, the applicant "može steći državljanstvo" without the proof. The other
conditions of čl. 11 are taken as met. -/
def withoutProof : Norm Situation File :=
  { source := law "čl. 11 st. 1 tač. e"
    enacted := 20140719
    scope := fun s => s.ground.NeedsTacE ∧ notReasonable.Holds s
    deontic := .permission fun _ c => c.originProof = false }

/-- Rulebook čl. 7 st. 1: an applicant under čl. 16 obtains the proof "код надлежног органа у Босни и Херцеговини и нема
обавезу да их прибавља у иностранству". -/
def refugees : Exception Situation :=
  { source := rulebook "čl. 7 st. 1", holds := fun s => s.ground = .statelessOrRefugee }

/-- The law's own exception, read into the rulebook. The rulebook does not write it in čl. 4. -/
def lawsException : Exception Situation :=
  { source := law "čl. 11 st. 1 tač. e", holds := fun s => notReasonable.Holds s }

/-- Rulebook čl. 4: "… доказ о невођењу кривичног поступка прибавља се у земљи поријекла странца и у Босни и
Херцеговини." -/
def fromBoth (exc : List (Exception Situation)) : Norm Situation File :=
  { source := rulebook "čl. 4"
    enacted := 20141007
    scope := fun s => s.ground.NeedsTacE
    exceptions := exc
    deontic := .duty fun _ c => c.originProof = true ∧ c.bihProof = true }

theorem unsettled (exc : List (Exception Situation)) :
    ¬ Settled withoutProof (fromBoth exc) ∧ ¬ Settled (fromBoth exc) withoutProof :=
  unsettled_of_rank_ne (by simp [withoutProof, fromBoth, law, rulebook]) (fun h => h) (fun h => h)

/-- A foreigner with permanent residence, neither a refugee nor stateless, whose country of origin is at war. -/
def witness : Situation := { ground := .naturalisation, originInaccessible := true }

/-- Every applicant but those of čl. 16, once the ministry finds that the proof cannot reasonably be asked for. -/
theorem genuineAt (s : Situation) (hg : s.ground.NeedsTacE) (hr : s.ground ≠ .statelessOrRefugee)
    (h : notReasonable.Holds s) : GenuineConflictAt withoutProof (fromBoth [refugees]) s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ⟨hg, h⟩, ⟨hg, ?_⟩, ⟨false, true⟩, rfl, by simp⟩, unsettled _⟩
  intro e he
  simp [fromBoth] at he
  subst he
  exact hr

/-- **BIH-3151.** The witness comes from a country at war and is no refugee. If the ministry finds that proof from there
cannot reasonably be asked for, tač. e lets the applicant acquire citizenship without it; čl. 4 still asks for it. The
state law has the same exception (čl. 9 st. 1 tač. g), so it does not take the permission away. -/
theorem conflict (h : Determined [notReasonable] witness) : GenuineConflict withoutProof (fromBoth [refugees]) :=
  ⟨witness, genuineAt witness trivial (by decide) (h _ (by simp))⟩

/-- Control: with the law's exception read into čl. 4 nothing collides. Against that reading: čl. 11 st. 2 of the rulebook
repeats the same words of the law for the release from the former citizenship ("се не може разумно захтијевати"), and
čl. 7 st. 1 writes who need not obtain this proof abroad. Čl. 4 has neither. -/
theorem no_collision_if_exception_read_in (s : Situation) :
    ¬ Collide withoutProof (fromBoth [refugees, lawsException]) s := by
  intro hc
  exact not_collide_of_defeated_right ⟨lawsException, by simp [fromBoth], hc.1.1.2⟩ hc

end BihLaw.Findings.Bih3151CrossCheck
