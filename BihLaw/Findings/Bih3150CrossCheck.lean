import BihLaw.Defeasible

/-!
# BIH-3150, second formalization (MH-2396)

Written from the claim and the articles alone. Zakon o državljanstvu Republike Srpske čl. 11 st. 1 tač. d looks only at
sentences passed in Republika Srpska; the rulebook on evidence, čl. 4, has every applicant bring proof of no conviction
from the country of origin. The state law on citizenship and its rulebook, which the same request also falls under, are
modelled as controls.
-/

namespace BihLaw.Findings.Bih3150CrossCheck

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

/-- The requests decided on the condition of tač. d. Čl. 16 waives other points only, so it stays in. -/
def Ground.NeedsTacD : Ground → Prop
  | .spouse => False
  | _ => True

/-- Where a sentence was passed. -/
inductive Place where
  | republikaSrpska
  | restOfBih
  | origin
  | thirdCountry
  deriving Repr, DecidableEq

/-- A sentence for a criminal offence. -/
structure Sentence where
  place : Place
  months : Nat
  /-- 'sa umišljajem' -/
  intent : Bool
  /-- Whole years from the sentence to the request. -/
  yearsBefore : Nat
  deriving Repr, DecidableEq

/-- "na duže od tri godine u periodu od osam godina", with intent. -/
def Sentence.Grave (x : Sentence) : Prop := 36 < x.months ∧ x.intent = true ∧ x.yearsBefore < 8

structure Situation where
  ground : Ground
  sentences : List Sentence
  deriving Repr, DecidableEq

/-- What the file holds on convictions. -/
structure File where
  /-- The record of sentences passed in Republika Srpska. -/
  rsRecord : Bool
  /-- 'Доказ о неосуђивању' obtained in the country of origin. -/
  originProof : Bool
  deriving Repr, DecidableEq

/-- State law on citizenship, čl. 9 st. 1 tač. e: "da nije osuđivan na izdržavanje kazne za krivična djela sa
predumišljajem na duže od tri godine u periodu od 8 godina od podnošenja zahtjeva", wherever sentenced. The entity
decides (čl. 31 st. 2), but its decision does not take effect if this is not met (čl. 32 st. 2; RS law čl. 33 st. 2). -/
def stateBar : Exception Situation :=
  { source := { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine"
                gazette := "Službeni glasnik BiH 22/16", article := "čl. 9 st. 1 tač. e, čl. 32 st. 2" }
    holds := fun s => ∃ x ∈ s.sentences, x.Grave }

/-- State rulebook 7/14 čl. 4: "Dokazi o neosuđivanju (nekažnjavanju) i o nevođenju krivičnog postupka … pribavljaju se u
zemlji porijekla", but for stateless persons and refugees (čl. 7 st. 1). -/
def stateProof : Exception Situation :=
  { source := { jurisdiction := .state, rank := .bylaw
                act := "Pravilnik o preciziranju dokaza o ispunjavanju uvjeta za sticanje državljanstva Bosne i Hercegovine naturalizacijom i olakšanom naturalizacijom"
                gazette := "Službeni glasnik BiH 7/14", article := "čl. 4" }
    holds := fun s => s.ground ≠ .statelessOrRefugee }

/-- Čl. 11 st. 1 tač. d: "da nije osuđivan u Republici Srpskoj na izdržavanje kazne za krivična djela sa umišljajem na
duže od tri godine u periodu od osam godina prije podnošenja zahtjeva". Who meets it "može steći državljanstvo": the
record of Republika Srpska shows all the condition asks. The other conditions of čl. 11 are taken as met. -/
def onlyRs (exc : List (Exception Situation)) : Norm Situation File :=
  { source := law "čl. 11 st. 1 tač. d"
    enacted := 20140719
    scope := fun s => s.ground.NeedsTacD ∧ ∀ x ∈ s.sentences, x.place = .republikaSrpska → ¬ x.Grave
    exceptions := exc
    deontic := .permission fun _ c => c.rsRecord = true }

/-- Rulebook čl. 7 st. 1: an applicant under čl. 16 obtains the proof "код надлежног органа у Босни и Херцеговини и нема
обавезу да их прибавља у иностранству". -/
def refugees : Exception Situation :=
  { source := rulebook "čl. 7 st. 1", holds := fun s => s.ground = .statelessOrRefugee }

/-- Rulebook čl. 4: "Доказ о неосуђивању прибавља се у земљи поријекла странца". -/
def fromOrigin : Norm Situation File :=
  { source := rulebook "čl. 4"
    enacted := 20141007
    scope := fun s => s.ground.NeedsTacD
    exceptions := [refugees]
    deontic := .duty fun _ c => c.originProof = true }

theorem unsettled (exc : List (Exception Situation)) :
    ¬ Settled (onlyRs exc) fromOrigin ∧ ¬ Settled fromOrigin (onlyRs exc) :=
  unsettled_of_rank_ne (by simp [onlyRs, fromOrigin, law, rulebook]) (fun h => h) (fun h => h)

/-- Sentenced in the country of origin to two years, five years before the request: outside tač. d by its place, and
outside the state law's condition by its length. -/
def witness : Situation :=
  { ground := .naturalisation
    sentences := [{ place := .origin, months := 24, intent := true, yearsBefore := 5 }] }

/-- **BIH-3150.** The witness was sentenced only in the country of origin, to two years. Tač. d of the law does not look at
that sentence, and the state law does not exclude the applicant either (`stateBar`); čl. 4 of the rulebook still asks for
proof of no conviction from there. -/
theorem conflict : GenuineConflict (onlyRs [stateBar]) fromOrigin := by
  refine ⟨witness, ⟨⟨⟨trivial, ?_⟩, ?_⟩, ⟨trivial, ?_⟩, ⟨true, false⟩, rfl, ?_⟩, unsettled _⟩
  · intro x hx _
    simp [witness] at hx
    subst hx
    simp [Sentence.Grave]
  · intro e he
    simp [onlyRs] at he
    subst he
    simp [stateBar, witness, Sentence.Grave]
  · intro e he
    simp [fromOrigin] at he
    subst he
    simp [refugees, witness]
  · simp

/-- Control: a grave sentence passed abroad excludes the applicant under the state law, so the law of Republika Srpska
gives them nothing the rulebook could take away. -/
theorem no_collision_if_grave_abroad (s : Situation) (x : Sentence) (hx : x ∈ s.sentences) (hg : x.Grave) :
    ¬ Collide (onlyRs [stateBar]) fromOrigin s :=
  not_collide_of_defeated_left ⟨stateBar, by simp [onlyRs], x, hx, hg⟩

/-- Control: if the state rulebook's proof from the country of origin is needed for the same request anyway, the law of
Republika Srpska does not allow a file without it, and nothing collides for anyone. The request is one for the
citizenship of BiH too (RS law čl. 2 st. 1; state law čl. 31 st. 2), so this reading is open. -/
theorem no_collision_if_state_proof_needed (s : Situation) :
    ¬ Collide (onlyRs [stateBar, stateProof]) fromOrigin s := by
  intro hc
  by_cases h : s.ground = .statelessOrRefugee
  · exact not_collide_of_defeated_right ⟨refugees, by simp [fromOrigin], h⟩ hc
  · exact not_collide_of_defeated_left ⟨stateProof, by simp [onlyRs], h⟩ hc

end BihLaw.Findings.Bih3150CrossCheck
