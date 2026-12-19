import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0266, cross-check (MH-621)

Second formalization, written without reading `BihLaw.Findings.Bih0266` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/canton-unsko-sanski/zakon-o-predskolskom-odgoju-i-obrazovanju/` (Službeni glasnik Unsko-sanskog
kantona 5/26, the original text; no amending law, `meta.json`).

**The law.** Zakon o predškolskom odgoju i obrazovanju (USK 5/26):

* čl. 5 st. 2 (in the article "Definiranje pojmova"): "Pedagoški standardi i normativi za predškolski odgoj
  i obrazovanje (u daljnjem tekstu: pedagoški standardi i normativi) predstavljaju akt koji sadrži mjerila
  … te ga donosi ministar Ministarstva obrazovanja, nauke, kulture i sporta Unsko-sanskog kantona (u
  daljnjem tekstu: Ministar)."
* čl. 34 st. 3: "Pedagoške standarde i normative iz stava (1) ovog člana donosi Vlada Unsko-sanskog
  kantona na prijedlog Ministarstva obrazovanja, nauke, kulture i sporta Unsko-sanskog kantona uz
  konsultacije sa reprezentativnim sindikatom." St. 1 names the act: "… u skladu s Pedagoškim
  standardima i normativima."
* čl. 15 st. 4: "Pedagoške standarde i normative iz stava (1) ovoga člana na prijedlog Ministarstva donosi
  Vlada uz konsultacije sa reprezentativnim Sindikatom." (St. 1: "… u skladu sa Pedagoškim standardima i
  normativima.")
* čl. 91 st. 1 tač. a: "Vlada će u roku od šest mjeseci od dana stupanja na snagu ovog Zakona, a na
  prijedlog Ministarstva … donijeti: a) Pedagoške standarde i normative (član 15. Zakona)".
* Scope and time: čl. 1 (the law governs preschool education in the canton); čl. 98 (in force on the
  eighth day after publication); the four provisions are of one act and in force from the same day. čl. 96
  st. 2 keeps the earlier standards (27/18, 31/21, 26/22, 25/25) only "Do donošenja Pedagoških standarda i
  normativa"; it says nothing about who adopts the new ones.

**The collision.** The act to be adopted: the Pedagoški standardi i normativi za predškolski odgoj i
obrazovanje of the canton, under this law. čl. 5 st. 2 gives the competence to adopt it to the minister,
čl. 34 st. 3 to the Government on the Ministry's proposal after consulting the representative union. One
act is adopted by one body: an act of the minister is not an act of the Government (a collegial body of
which the minister is one member), and vice versa. No adoption honours both (`conflict`). čl. 15 st. 4
says what čl. 34 st. 3 says (`conflict_art15`).

**Priority.** One act, so *posterior* does not apply. Both provisions govern the same act (čl. 34 st. 3
and čl. 15 st. 4 name it as "iz stava (1)", i.e. the Pedagoški standardi i normativi, the term čl. 5 st. 2
defines for the whole law): the same conditions, so *specialis* does not apply either. No provision says
which prevails. Genuine (`unsettled_within_act`).

**Readings.**

* "donosi X" is read as a rule of competence: the act is lawfully adopted only by X (a duty on the act's
  adoption that its adopter be X). Read as two bare empowerments (each body *may* adopt it), the
  framework sees no clash (two permissions never clash), but the law would then let two bodies adopt two
  different acts under one name, which the definitions article (the act, singular, "ga donosi") excludes.
* čl. 5 st. 2 is a definitions article; its clause "te ga donosi ministar" is still an operative rule of
  competence, the only one in the law that names the minister for this act.
* čl. 91 st. 1 tač. a (Government, six months) is not modelled as a separate norm: it is the deadline
  clause for the act whose competence čl. 15 st. 4 and čl. 34 st. 3 already give the Government, and it
  agrees with them. Its six-month deadline is no condition of the competence rules.
* The Government's duty is encoded with all three of its elements (adopted by the Government, on the
  Ministry's proposal, after consulting the representative union); the clash rests on the adopter alone.
-/

namespace BihLaw.Findings.Bih0266CrossCheck

open BihLaw

/-- A body that may adopt a cantonal act. -/
inductive Body where
  /-- the minister of education, science, culture and sport of the canton (čl. 5 st. 2 "Ministar") -/
  | minister
  /-- the Government of the Unsko-sanski canton (čl. 14 st. 5 "Vlada") -/
  | government
  /-- any other body -/
  | other
  deriving Repr, DecidableEq

/-- An act to be adopted under the law. -/
structure Situation where
  /-- the act is the Pedagoški standardi i normativi za predškolski odgoj i obrazovanje (čl. 5 st. 2) -/
  preschoolStandards : Bool
  deriving Repr, DecidableEq

/-- How the act is adopted. -/
structure Conduct where
  adopter : Body
  /-- adopted on the proposal of the Ministry -/
  ministryProposal : Bool
  /-- adopted after consultation with the representative union -/
  unionConsulted : Bool
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 5/26", article }

/-- čl. 5 st. 2: the Pedagoški standardi i normativi "… te ga donosi ministar Ministarstva obrazovanja,
nauke, kulture i sporta Unsko-sanskog kantona". Condition: the act is those standards. Duty: the minister
adopts it. -/
def byMinister : Norm Situation Conduct :=
  { source := src "čl. 5 st. 2",
    scope := fun s => s.preschoolStandards = true,
    deontic := .duty fun _ c => c.adopter = .minister }

/-- čl. 34 st. 3: "Pedagoške standarde i normative iz stava (1) ovog člana donosi Vlada Unsko-sanskog
kantona na prijedlog Ministarstva … uz konsultacije sa reprezentativnim sindikatom." Condition: the act is
those standards. Duty: the Government adopts it, on the Ministry's proposal, after consulting the union. -/
def byGovernment : Norm Situation Conduct :=
  { source := src "čl. 34 st. 3",
    scope := fun s => s.preschoolStandards = true,
    deontic := .duty fun _ c =>
      c.adopter = .government ∧ c.ministryProposal = true ∧ c.unionConsulted = true }

/-- čl. 15 st. 4: "Pedagoške standarde i normative iz stava (1) ovoga člana na prijedlog Ministarstva
donosi Vlada uz konsultacije sa reprezentativnim Sindikatom." The same duty as čl. 34 st. 3. -/
def byGovernment15 : Norm Situation Conduct :=
  { byGovernment with source := src "čl. 15 st. 4" }

/-- The witness: the adoption of the canton's Pedagoški standardi i normativi za predškolski odgoj i
obrazovanje under the law. -/
def witness : Situation := { preschoolStandards := true }

theorem collide_of {g : Norm Situation Conduct}
    (hg : g.applies witness)
    (hd : g.deontic = .duty fun _ c =>
      c.adopter = .government ∧ c.ministryProposal = true ∧ c.unionConsulted = true) :
    Collide byMinister g witness := by
  refine ⟨⟨rfl, fun e he => by cases he⟩, hg, ?_⟩
  rw [hd]
  intro c ⟨h1, h2, _⟩
  rw [h1] at h2
  cases h2

theorem collide : Collide byMinister byGovernment witness :=
  collide_of ⟨rfl, fun e he => by cases he⟩ rfl

theorem unsettled : ¬ Settled byMinister byGovernment ∧ ¬ Settled byGovernment byMinister :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The adoption of the canton's Pedagoški standardi i normativi za predškolski odgoj i obrazovanje:
čl. 5 st. 2 has the minister adopt it, čl. 34 st. 3 the Government on the Ministry's proposal. No adoption
is both; same act, same conditions, no priority clause: genuine. -/
theorem conflict : GenuineConflict byMinister byGovernment :=
  ⟨witness, collide, unsettled⟩

/-- čl. 5 st. 2 against čl. 15 st. 4, the same way. -/
theorem conflict_art15 : GenuineConflict byMinister byGovernment15 :=
  ⟨witness, collide_of ⟨rfl, fun e he => by cases he⟩ rfl,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: the two Government provisions never collide (same duty). -/
theorem no_collide_government (s : Situation) : ¬ Collide byGovernment byGovernment15 s :=
  fun h => h.2.2 ⟨.government, true, true⟩ ⟨⟨rfl, rfl, rfl⟩, ⟨rfl, rfl, rfl⟩⟩

end BihLaw.Findings.Bih0266CrossCheck
