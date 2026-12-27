import BihLaw.Defeasible

/-!
# BIH-3469: national composition of the civil servants and employees of the ministries and municipal bodies of Unsko-sanski kanton: broadly by the last census (USK Zakon o državnoj službi čl. 4 st. 1) vs by the 1991 census until Annex 7 is fully implemented (Constitution of the canton čl. IV.5, VI.3)

Formalized in MH-2505, on the model of BIH-1421 (the same čl. 4 against the federal Constitution čl. V.1 tač. c, VI.1 tač. c). Here both norms are of one legal order.

Zakon o državnoj službi u Unsko-sanskom kantonu:
* čl. 4 st. 1: 'Struktura državnih službenika i namještenika u organima državne službe okvirno odražava nacionalnu strukturu stanovništva prema posljednjem popisu
  stanovništva.' St. 2: the Government of the canton and the other competent bodies supervise it. Čl. 94 tač. a fines the head for a staffing policy against čl. 4.
* čl. 1: the administration bodies of the canton. Čl. 93: also civil servants and employees 'u gradskim i općinskim organima uprave', 'ako posebnim zakonom nije drugačije propisano'.

Ustav Unsko-sanskog kantona:
* čl. IV.5 st. 1, 2: 'Kanton će … osiguravati da konstitutivni narodi i pripadnici grupe ostalih budu proporcionalno zastupljeni u ministarstvima kantona. Takva
  proporcionalna zastupljenost u skladu je sa popisom stanovništva iz 1991. godine, do potpune provedbe Aneksa 7.'
* čl. VI.3 st. 1, 2: 'Konstitutivni narodi i pripadanici ostalih bit će proporcionalno zastupljeni u općinskim organima vlasti. Takva zastupljenost će odražavati popis
  stanovništva iz 1991. godine, do potpune provedbe Aneksa 7. u skladu sa članom IX. 11a. Ustava Federacije.'
* čl. X.11: 'Objavljeni rezultati popisa stanovništva iz 1991. godine koristit će se u proračunima koje zahtijevaju ustav i zakon Federacije i Kantona.'
* čl. IX.2: 'Zakoni, drugi propisi i opći akti u Kantonu moraju biti u skladu s ovim Ustavom'.

Modelling choices.
* Situation: a cantonal ministry, a municipal body or another body under the law, and one constituent people (or the Others) with its share, per mille, of the population
  concerned in the 1991 census and in the last one. The figures are not legal texts and not in corpus/: the witness is illustrative.
* Conduct: that people's share, per mille, of the staff of the body, civil servants and employees together.
* **'Okvirno'** is an open term on the pair (share of the staff, share in the last census): a margin around the last census, not leave to take another census as the base. The theorem
  assumes that the 1991 share falls outside it; inside it nothing collides (`no_collision_if_broadly`).
* 'Proporcionalno' may leave room for whole posts too: `conflict_with_margin` gives the Constitution's norm a margin of its own.
* 'Do potpune provedbe Aneksa 7.' is an open term, as in BIH-0390 and BIH-1421.
* Čl. 4 st. 1 is read body by body, as the fine of the head supposes.
* Čl. 93 gives way to a 'poseban zakon'. The Constitution is not one: no `yields`.
* **Priority.** One legal order, constitution against law: the higher rank names the norm to apply (`constitution_prevails`) and does not settle (`unsettled_of_rank_ne`), whatever
  the dates (`conflict_any_dates`).
-/

namespace BihLaw.Findings.Bih3469

open BihLaw

def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o državnoj službi u Unsko-sanskom kantonu",
    gazette := "Službeni glasnik Unsko-sanskog kantona 14/17, 15/20, 27/25", article }

def constitutionSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .constitution, act := "Ustav Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 1/04 (prečišćeni tekst; Sl. list 1/95, 2/97, Sl. glasnik 9/99, 5/00, 3/03, 11/03), 11/04",
    article }

inductive Body where
  /-- A ministry of the canton (law čl. 1; Constitution čl. IV.5). -/
  | ministry
  /-- A municipal administration body (law čl. 93; Constitution čl. VI.3). -/
  | municipal
  /-- Another body under the law, for example an independent cantonal administration. -/
  | other
  deriving DecidableEq, Repr

/-- One people in the staffing of a body. -/
structure Staffing where
  body : Body
  /-- The people's share of the population in the 1991 census, per mille. -/
  share1991 : Nat
  /-- Its share in the last census, per mille. -/
  shareLast : Nat
  deriving DecidableEq, Repr

/-- A composition beside the structure it should reflect. -/
structure Match where
  /-- the people's share of the staff, per mille -/
  actual : Nat
  /-- its share in the last census, per mille -/
  census : Nat
  deriving DecidableEq, Repr

/-- Čl. 4 st. 1: 'okvirno odražava'. -/
def broadly : OpenTerm Match :=
  { term := "okvirno odražava", source := lawSource "čl. 4 st. 1"
    decidedBy := "the Government of the canton and the other competent bodies that supervise the composition (čl. 4 st. 2)"
    why := "the law does not say how far the composition may depart from the census" }

/-- Annex 7 is not yet fully implemented. -/
def annex7Pending : OpenTerm Staffing :=
  { term := "do potpune provedbe Aneksa 7.", source := constitutionSource "čl. IV.5 st. 2, VI.3 st. 2"
    decidedBy := "not named by the Constitution of the canton; in a dispute, the Constitutional Court of the Federation"
    why := "the Constitution gives no criterion or body for when Annex 7 is fully implemented" }

/-- Čl. 4 st. 1 with čl. 1 and 93 (quoted above). Conditions encoded: any body under the law (every situation). -/
def lastCensus : Norm Staffing Nat :=
  { source := lawSource "čl. 4 st. 1"
    scope := fun _ => True
    deontic := .duty fun s target => broadly.Holds ⟨target, s.shareLast⟩ }

/-- `x` is within `m` per mille of `y`. -/
def Within (m x y : Nat) : Prop := x ≤ y + m ∧ y ≤ x + m

/-- The Constitution's rule for one kind of body, with a margin of `m` per mille. Conditions encoded: that kind of body; Annex 7 not fully implemented. -/
def census1991 (article : String) (b : Body) (m : Nat) : Norm Staffing Nat :=
  { source := constitutionSource article
    scope := fun s => s.body = b ∧ annex7Pending.Holds s
    deontic := .duty fun s target => Within m target s.share1991 }

/-- Čl. IV.5 st. 1, 2 (quoted above): the ministries of the canton. -/
def ministries : Norm Staffing Nat := census1991 "čl. IV.5 st. 1, 2" .ministry 0

/-- Čl. VI.3 st. 1, 2 (quoted above): the municipal bodies. -/
def municipalBodies : Norm Staffing Nat := census1991 "čl. VI.3 st. 1, 2" .municipal 0

theorem collide (article : String) {m : Nat} {s : Staffing} (h7 : Determined [annex7Pending] s)
    (hn : ∀ c, Within m c s.share1991 → ¬ broadly.Holds ⟨c, s.shareLast⟩) :
    Collide lastCensus (census1991 article s.body m) s :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl ⟨rfl, h7 _ (List.Mem.head _)⟩,
    fun c ⟨h1, h2⟩ => hn c h2 h1⟩

/-- The norms collide genuinely where no share within the Constitution's margin around 1991 broadly reflects the last census. -/
theorem conflict_with_margin (article : String) {m : Nat} {s : Staffing} (h7 : Determined [annex7Pending] s)
    (hn : ∀ c, Within m c s.share1991 → ¬ broadly.Holds ⟨c, s.shareLast⟩) :
    GenuineConflictAt lastCensus (census1991 article s.body m) s :=
  ⟨collide article h7 hn, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- For exact shares: every people whose 1991 share does not broadly reflect the last census. -/
theorem conflict_of_shares (article : String) {s : Staffing} (h7 : Determined [annex7Pending] s)
    (hn : ¬ broadly.Holds ⟨s.share1991, s.shareLast⟩) : GenuineConflictAt lastCensus (census1991 article s.body 0) s :=
  conflict_with_margin article h7 fun c hc => by
    have : c = s.share1991 := by unfold Within at hc; omega
    exact this ▸ hn

/-- Witness (illustrative shares, not census figures): a cantonal ministry, a people with 300 per mille of the population in 1991 and 50 in the last census. -/
def witness : Staffing := { body := .ministry, share1991 := 300, shareLast := 50 }

/-- While Annex 7 is not fully implemented, and if 300 per mille does not broadly reflect 50, no composition of the ministry's staff meets both the law and the Constitution. -/
theorem conflict (h7 : Determined [annex7Pending] witness) (hn : ¬ broadly.Holds ⟨300, 50⟩) : GenuineConflict lastCensus ministries :=
  ⟨witness, conflict_of_shares _ h7 hn⟩

/-- The same people in a municipal body (law čl. 93; Constitution čl. VI.3). -/
def municipalWitness : Staffing := { witness with body := .municipal }

theorem conflict_municipal (h7 : Determined [annex7Pending] municipalWitness) (hn : ¬ broadly.Holds ⟨300, 50⟩) :
    GenuineConflict lastCensus municipalBodies :=
  ⟨municipalWitness, conflict_of_shares _ h7 hn⟩

/-- The pair is genuine whatever the dates of the two texts. -/
theorem conflict_any_dates (h7 : Determined [annex7Pending] witness) (hn : ¬ broadly.Holds ⟨300, 50⟩) (d e : Nat) :
    GenuineConflict { lastCensus with enacted := d } { ministries with enacted := e } :=
  ⟨witness, (conflict_of_shares "čl. IV.5 st. 1, 2" h7 hn).1, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The Constitution is the norm to apply (rank; čl. IX.2). -/
theorem constitution_prevails (h7 : Determined [annex7Pending] witness) (hn : ¬ broadly.Holds ⟨300, 50⟩) :
    Prevails ministries lastCensus witness :=
  have hc := (conflict_of_shares "čl. IV.5 st. 1, 2" h7 hn).1
  (superior_beats_posterior (a := ministries) (b := lastCensus) rfl (by decide) (fun h => h) (fun h => h) hc.2.1 hc.1).2

/-- Control: what 'okvirno' allows. Where the 1991 share does broadly reflect the last census, that share meets both norms. -/
theorem no_collision_if_broadly (article : String) (b : Body) (s : Staffing)
    (h : broadly.Holds ⟨s.share1991, s.shareLast⟩) : ¬ Collide lastCensus (census1991 article b 0) s :=
  fun ⟨_, _, hc⟩ => hc s.share1991 ⟨h, ⟨Nat.le_refl _, Nat.le_refl _⟩⟩

end BihLaw.Findings.Bih3469
