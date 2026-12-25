import BihLaw.Defeasible

/-!
# BIH-1925: post addressed to a body in Zapadnohercegovački kanton: passed on unopened to the head or an authorised officer (FBiH Pravilnik o kancelarijskom poslovanju čl. 21 st. 1) vs opened by the employee responsible for office work (ŽZH Pravilnik o uredskom poslovanju čl. 38 st. 1)

Formalized in MH-1399. Federal rulebook: Službene novine Federacije BiH 96/19, 91/23, applied from 1. 1. 2020. Cantonal rulebook: Narodne novine Županije
Zapadnohercegovačke 1/21, in force on 14. 2. 2021. Both name the administrative bodies of the canton, its cities and municipalities (čl. 1 of each).

Modelling choices.
* Situation: one item of post the registry received, and whom (if anyone) the head has authorised under federal čl. 21 st. 3. Conduct: who opens the item.
* 'Neotvorenu dostaviti' to the head or the authorised officer means that nobody else opens it first; those two may.
* The cantonal čl. 39 st. 1 confirms the order of steps: the head receives 'svu poštu, otvorenu i neotvorenu' and opens only what is still closed.
* If the head has authorised the very employee who runs the registry, both rules are met (`no_collision_if_registry_authorised`). The federal rule needs a
  civil servant ('državnog službenika') and a special decision on opening the post ('posebno rješenje'), and leaves it to the head ('može'). The
  cantonal decision of čl. 6 st. 1 names an employee responsible for office work and need not say anything about opening post, so it is not that
  authorisation by itself. The witness has none.
* Exceptions: federal čl. 22 (tenders and competitions), 23 (urgent post out of hours), 24 (post in an employee's name); cantonal čl. 38 st. 2 (secret
  items, items with a person's name, marked tender items), 39 st. 2, 40 st. 1.
* Whether the Federation may prescribe the office work of cantonal and municipal bodies is the doubt of BIH-1455; it is not modelled. Cantonal čl. 108 ends
  the application of other office-work regulations in the canton; a cantonal minister cannot do that to a federal one, so it decides nothing here.
-/

namespace BihLaw.Findings.Bih1925

open BihLaw

inductive Person where
  | head
  /-- the employee responsible for office work (cantonal čl. 6 st. 1) -/
  | registryEmployee
  | otherOfficer
  deriving DecidableEq, Repr

/-- An item of post a body in the canton received. -/
structure Item where
  /-- it came in a closed envelope -/
  closed : Bool
  /-- it is addressed to the body -/
  toBody : Bool
  secret : Bool
  /-- a person's name stands on the envelope -/
  personalName : Bool
  /-- it concerns a tender, public procurement or competition -/
  tender : Bool
  /-- urgent and received out of hours in a body with a duty service -/
  urgentOutOfHours : Bool
  /-- the civil servant the head authorised by a special decision to open the post -/
  authorised : Option Person
  deriving Repr

def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 96/19, 91/23", article }

def canton (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw,
    act := "Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/21", article }

/-- Federal čl. 21 st. 1: "Ovlašteni zaposlenik pisarnice dužan je cjelokupnu primljenu poštu neotvorenu dostaviti rukovodiocu organa iz člana 1. ovog pravilnika,
odnosno službeniku ovlaštenom za otvaranje i pregledanje pošte." St. 3: the head "može ovlastiti određenog državnog službenika … o čemu donosi posebno rješenje".
Exceptions: čl. 22 ("otvara radno tijelo"), 23 st. 1 ("otvara dežurni službenik"), 24 st. 1 ("uručuje se neotvorena tom licu"). -/
def fbihUnopened : Norm Item Person :=
  { source := fbih "čl. 21 st. 1, 3"
    enacted := 20191228
    scope := fun _ => True
    exceptions := [{ source := fbih "čl. 22", holds := fun i => i.tender = true },
      { source := fbih "čl. 23 st. 1", holds := fun i => i.urgentOutOfHours = true },
      { source := fbih "čl. 24 st. 1", holds := fun i => i.personalName = true }]
    deontic := .duty fun i p => p = .head ∨ i.authorised = some p }

/-- Cantonal čl. 38 st. 1: "Pošiljke primljene u zatvorenim kovertama naslovljene na obveznika vođenja uredskog poslovanja otvara uposlenik odgovoran za vođenje
uredskog poslovanja." Exceptions: čl. 38 st. 2 ("ne smije otvoriti pošiljke označene određenim stupnjem tajnosti", with "osobno ime", "u vezi s licitacijom …"),
39 st. 2 ("otvara povjerenstvo"), 40 st. 1 ("otvara dežurni uposlenik"). -/
def cantonRegistryOpens : Norm Item Person :=
  { source := canton "čl. 38 st. 1"
    enacted := 20210214
    scope := fun i => i.closed = true ∧ i.toBody = true
    exceptions := [{ source := canton "čl. 38 st. 2", holds := fun i => i.secret = true ∨ i.personalName = true },
      { source := canton "čl. 38 st. 2, čl. 39 st. 2", holds := fun i => i.tender = true },
      { source := canton "čl. 40 st. 1", holds := fun i => i.urgentOutOfHours = true }]
    deontic := .duty fun _ p => p = .registryEmployee }

/-- An ordinary closed letter to the body. -/
structure Item.Ordinary (i : Item) : Prop where
  closed : i.closed = true
  toBody : i.toBody = true
  secret : i.secret = false
  personalName : i.personalName = false
  tender : i.tender = false
  urgent : i.urgentOutOfHours = false

/-- Every ordinary letter collides unless the registry's employee is the authorised officer. -/
theorem collide {i : Item} (h : i.Ordinary) (ha : i.authorised ≠ some .registryEmployee) :
    Collide fbihUnopened cantonRegistryOpens i := by
  refine ⟨⟨trivial, ?_⟩, ⟨⟨h.closed, h.toBody⟩, ?_⟩, ?_⟩
  · simp [fbihUnopened, h.tender, h.urgent, h.personalName]
  · simp [cantonRegistryOpens, h.secret, h.tender, h.urgent, h.personalName]
  · intro p ⟨h1, h2⟩
    have h2 : p = .registryEmployee := h2
    subst h2
    rcases h1 with h1 | h1
    · exact Person.noConfusion h1
    · exact ha h1

theorem no_collision_if_registry_authorised {i : Item} (ha : i.authorised = some .registryEmployee) :
    ¬ Collide fbihUnopened cantonRegistryOpens i :=
  fun hc => hc.2.2 .registryEmployee ⟨Or.inr ha, rfl⟩

def witness : Item :=
  { closed := true, toBody := true, secret := false, personalName := false, tender := false, urgentOutOfHours := false, authorised := none }

/-- The witness in words: a citizen's closed letter, addressed to a municipal service and to nobody by name, comes by ordinary post in working hours. The head has
authorised nobody to open the post. The federal rulebook has the registry hand it to the head unopened; the cantonal one has the registry's employee open it. The
rulebooks belong to two legal orders and neither yields to the other. -/
theorem conflict : GenuineConflict fbihUnopened cantonRegistryOpens :=
  ⟨witness, collide ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩ (fun h => Option.noConfusion h),
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1925
