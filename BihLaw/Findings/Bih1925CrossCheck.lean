import BihLaw.Defeasible

/-!
# BIH-1925, second formalization (MH-1743): who opens the post

Written without sight of the first module. Read in `corpus/`: the federal Pravilnik o kancelarijskom poslovanju (96/19, 91/23), čl. 1–4, 17, 21–25, 28, 87; the cantonal
Pravilnik (1/21), čl. 1–6, 38–41, 47; the two laws on the organisation of the administration.

**Both rulebooks bind the same bodies.** The federal one is made under čl. 153 of the federal Zakon o organizaciji organa uprave (35/05), which
names cantonal, municipal and city bodies, and čl. 145 st. 3 of that law orders office work to be kept as that rulebook lays down. The cantonal
one is made under čl. 131 st. 4 of the canton's law (9/06, 6/20) and has no clause that gives way to federal rules or claims priority. Two legal
orders, so neither *lex posterior* nor *lex specialis* orders them.
-/

namespace BihLaw.Findings.Bih1925CrossCheck

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 96/19, 91/23"
    article := article }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw
    act := "Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj"
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/21"
    article := article }

/-- The employee responsible for office work (cantonal čl. 6 st. 1), as the federal čl. 21 sees that person. -/
inductive Standing where
  /-- is the head of the body -/
  | head
  /-- a civil servant whom the head has authorised by a separate decision to open the post (federal čl. 21 st. 3) -/
  | authorised
  /-- neither: no such decision, or not a civil servant, whom st. 3 does not allow to be authorised -/
  | neither
  deriving DecidableEq

/-- A piece of post received by the registry of a body to which both rulebooks apply (federal čl. 1; cantonal čl. 1 and 2). -/
structure Post where
  inCanton : Bool
  closedEnvelope : Bool
  addressedToBody : Bool
  /-- a person's name stands beside the body's name -/
  namesPerson : Bool
  /-- marked with a degree of secrecy -/
  secret : Bool
  /-- of a tender, competition or procurement -/
  tender : Bool
  /-- urgent, received outside working hours where the body has a duty service -/
  urgentOutsideHours : Bool
  responsible : Standing

/-- How the piece is handled. -/
structure Handling where
  /-- the employee responsible for office work opens it -/
  openedByResponsible : Bool
  /-- it is already open when it reaches the head, or the officer authorised to open post -/
  openOnReachingHead : Bool

/-- Čl. 21 st. 1: "Ovlašteni zaposlenik pisarnice dužan je cjelokupnu primljenu poštu neotvorenu dostaviti rukovodiocu organa iz člana 1. ovog
pravilnika, odnosno službeniku ovlaštenom za otvaranje i pregledanje pošte." That officer is one authorised under st. 3 ("može ovlastiti
određenog državnog službenika u tom organu … o čemu donosi posebno rješenje"). The words 'po pravilu' of st. 2 qualify who opens, not that the
post arrives unopened, so nothing here rests on st. 2. Exceptions: čl. 22 (tenders), 23 (urgent post), 24 (post to a named person). -/
def deliverUnopened : Norm Post Handling :=
  { source := federal "čl. 21 st. 1"
    enacted := 20191228
    scope := fun _ => True
    exceptions :=
      [{ source := federal "čl. 22", holds := fun s => s.tender = true },
       { source := federal "čl. 23 st. 1", holds := fun s => s.urgentOutsideHours = true },
       { source := federal "čl. 24 st. 1", holds := fun s => s.namesPerson = true }]
    deontic := .duty fun _ c => c.openOnReachingHead = false }

/-- Čl. 38 st. 1: "Pošiljke primljene u zatvorenim kovertama naslovljene na obveznika vođenja uredskog poslovanja otvara uposlenik odgovoran za
vođenje uredskog poslovanja." Čl. 39 st. 1: "Svu poštu, otvorenu i neotvorenu, ovlašteni uposlenik pisarnice dostavlja rukovoditelju, koji vrši
otvaranje neotvorene pošte …": the post of čl. 38 st. 1 is opened first and reaches the head open. Where the responsible employee is the head or
the authorised officer, no such order is needed. Exceptions: čl. 38 st. 2 (secret, to a named person, tenders), čl. 40 (urgent post). -/
def responsibleOpens : Norm Post Handling :=
  { source := cantonal "čl. 38 st. 1"
    enacted := 20210214
    scope := fun s => s.inCanton = true ∧ s.closedEnvelope = true ∧ s.addressedToBody = true
    exceptions :=
      [{ source := cantonal "čl. 38 st. 2",
         holds := fun s => s.secret = true ∨ s.namesPerson = true ∨ s.tender = true },
       { source := cantonal "čl. 40 st. 1", holds := fun s => s.urgentOutsideHours = true }]
    deontic := .duty fun s c =>
      c.openedByResponsible = true ∧ (s.responsible = .neither → c.openOnReachingHead = true) }

/-- An ordinary letter to a ministry of the canton, in working hours; the responsible employee has no decision under čl. 21 st. 3. -/
def witness : Post :=
  { inCanton := true, closedEnvelope := true, addressedToBody := true, namesPerson := false, secret := false, tender := false,
    urgentOutsideHours := false, responsible := .neither }

theorem deliverUnopened_applies : deliverUnopened.applies witness :=
  ⟨trivial, by simp [deliverUnopened, witness]⟩

theorem responsibleOpens_applies : responsibleOpens.applies witness :=
  ⟨⟨rfl, rfl, rfl⟩, by simp [responsibleOpens, witness]⟩

/-- **Passed on unopened against opened first.** An ordinary closed letter addressed to a ministry has to reach the head unopened, and has to be
opened before that by the employee responsible for office work, whom nobody has authorised under čl. 21 st. 3. -/
theorem conflict : GenuineConflict deliverUnopened responsibleOpens :=
  ⟨witness, ⟨deliverUnopened_applies, responsibleOpens_applies, fun c h => by
      have h1 : c.openOnReachingHead = false := h.1
      have h2 : c.openOnReachingHead = true := h.2.2 rfl
      rw [h1] at h2; cases h2⟩,
    unsettled_of_order_ne (by simp [deliverUnopened, responsibleOpens, cantonal, federal]) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- Where the responsible employee is the head or holds the authorisation of čl. 21 st. 3, both are honoured: the way out the head has if that
employee is a civil servant. So the authorisation is a condition of the conflict. -/
theorem none_if_authorised (s : Post) (hs : s.responsible ≠ .neither) : ¬ Collide deliverUnopened responsibleOpens s :=
  fun h => h.2.2 ⟨true, false⟩ ⟨rfl, rfl, fun e => absurd e hs⟩

/-- Nothing collides on post to a named person, for a tender, or urgent post outside working hours. -/
theorem none_on_excepted_post (s : Post) (hs : s.namesPerson = true ∨ s.tender = true ∨ s.urgentOutsideHours = true) :
    ¬ Collide deliverUnopened responsibleOpens s := by
  apply not_collide_of_defeated_left
  rcases hs with h | h | h
  · exact ⟨_, .tail _ (.tail _ (.head _)), h⟩
  · exact ⟨_, .head _, h⟩
  · exact ⟨_, .tail _ (.head _), h⟩

end BihLaw.Findings.Bih1925CrossCheck
