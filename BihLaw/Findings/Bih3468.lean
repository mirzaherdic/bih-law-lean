import BihLaw.Defeasible

/-!
# BIH-3468: national composition of the employees of the USK Ministry of Internal Affairs and its Police Administration: by the last census (USK Zakon o unutrašnjim poslovima čl. 5) vs by the 1991 census until Annex 7 is fully implemented (Constitution of the canton čl. IV.5)

Formalized in MH-2505, on the model of BIH-0390 (the same čl. 5 against the federal Constitution čl. V.1 tač. c). Here both norms are of one legal order.

Zakon o unutrašnjim poslovima Unsko-sanskog kantona:
* čl. 5: 'Sastav zaposlenih u Ministarstvu i Upravi policije odražava nacionalnu strukturu stanovništva na teritoriji koju obuhvata Kanton, prema posljednjem popisu
  stanovništva u Bosni i Hercegovini.'
* čl. 3 st. 1: 'Uprava policije je kantonalna uprava u sastavu Ministarstva'. Čl. 2 st. 2: the Ministry's work rests on the Constitution of the canton, among others.

Ustav Unsko-sanskog kantona:
* čl. IV.5 st. 1, 2: 'Kanton će … osiguravati da konstitutivni narodi i pripadnici grupe ostalih budu proporcionalno zastupljeni u ministarstvima kantona. Takva
  proporcionalna zastupljenost u skladu je sa popisom stanovništva iz 1991. godine, do potpune provedbe Aneksa 7.'
* čl. X.11: 'Objavljeni rezultati popisa stanovništva iz 1991. godine koristit će se u proračunima koje zahtijevaju ustav i zakon Federacije i Kantona.'
* čl. IX.2: 'Zakoni, drugi propisi i opći akti u Kantonu moraju biti u skladu s ovim Ustavom'.
* čl. V.B.5 tač. e has the Government see that the police reflect the population of the canton and of each municipality, without naming a census; it is no part of the pair.

Modelling choices.
* Situation: posts in the Ministry itself or in its Police Administration, and one constituent people (or the Others) with its share, per mille, of the canton's population in the
  1991 census and in the last one. The figures are not legal texts and not in corpus/: the witness is illustrative, `conflict_of_shares_ne` holds for any people whose shares differ.
* Conduct: that people's share of the employees, per mille.
* **'U skladu je sa popisom'** is read as the measure of the representation st. 1 orders, as BIH-0390 did for the same sentence of the federal Constitution. 'Odražava' and
  'proporcionalno' are read alike.
* **Rounding.** Exact shares are not needed: with a margin on each side the norms still collide when the two censuses lie further apart than both margins (`conflict_with_margins`).
* **The Police Administration** is 'u sastavu Ministarstva', so the constitutional rule is read to cover it. The witness is in the Ministry itself, so nothing turns on it.
* Open term: 'do potpune provedbe Aneksa 7.' No body or criterion is named; the theorem takes as hypothesis that it is not yet fully implemented.
* **Priority.** One legal order, constitution against law. The higher rank names the norm to apply (`constitution_prevails`) and does not settle; *specialis* and
  *posterior* do not reach across ranks (`unsettled_of_rank_ne`), whatever the dates (`conflict_any_dates`).
-/

namespace BihLaw.Findings.Bih3468

open BihLaw

inductive Unit where
  | ministryProper
  | policeAdministration
  deriving DecidableEq, Repr

/-- Filling posts in the Ministry, for one people of the canton. -/
structure Staffing where
  unit : Unit
  /-- The people's share of the canton's population in the 1991 census, per mille. -/
  share1991 : Nat
  /-- Its share in the last census, per mille. -/
  shareLast : Nat
  deriving DecidableEq, Repr

def lawSource : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o unutrašnjim poslovima Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 13/16, 16/17, 8/24", article := "čl. 5" }

def constitutionSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .constitution, act := "Ustav Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 1/04 (prečišćeni tekst; Sl. list 1/95, 2/97, Sl. glasnik 9/99, 5/00, 3/03, 11/03), 11/04",
    article }

/-- Annex 7 is not yet fully implemented. -/
def annex7Pending : OpenTerm Staffing :=
  { term := "do potpune provedbe Aneksa 7.", source := constitutionSource "čl. IV.5 st. 2"
    decidedBy := "not named by the Constitution of the canton; in a dispute, the Constitutional Court of the Federation"
    why := "the Constitution gives no criterion or body for when Annex 7 is fully implemented" }

/-- `x` is within `m` per mille of `y`. -/
def Within (m x y : Nat) : Prop := x ≤ y + m ∧ y ≤ x + m

/-- Čl. 5 (quoted above), with a margin of `m` per mille. Conditions encoded: the employees of the Ministry and of the Police Administration (every situation). -/
def lastCensus (m : Nat) : Norm Staffing Nat :=
  { source := lawSource
    scope := fun _ => True
    deontic := .duty fun s target => Within m target s.shareLast }

/-- Čl. IV.5 st. 1, 2 (quoted above), with a margin of `m` per mille. Conditions encoded: a ministry of the canton (every situation); Annex 7 not fully implemented. -/
def census1991 (m : Nat) : Norm Staffing Nat :=
  { source := constitutionSource "čl. IV.5 st. 1, 2"
    scope := fun s => annex7Pending.Holds s
    deontic := .duty fun s target => Within m target s.share1991 }

theorem collide {v w : Nat} {s : Staffing} (h : Determined [annex7Pending] s)
    (hd : s.share1991 + v + w < s.shareLast ∨ s.shareLast + v + w < s.share1991) : Collide (lastCensus v) (census1991 w) s := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl (h _ (List.Mem.head _)), ?_⟩
  intro c ⟨h1, h2⟩
  have h1 : Within v c s.shareLast := h1
  have h2 : Within w c s.share1991 := h2
  unfold Within at h1 h2
  omega

/-- Whatever margins the two texts allow, the norms collide where the censuses lie further apart than both together. -/
theorem conflict_with_margins {v w : Nat} {s : Staffing} (h : Determined [annex7Pending] s)
    (hd : s.share1991 + v + w < s.shareLast ∨ s.shareLast + v + w < s.share1991) :
    GenuineConflictAt (lastCensus v) (census1991 w) s :=
  ⟨collide h hd, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- For exact shares: every people whose share differs between the two censuses. -/
theorem conflict_of_shares_ne {s : Staffing} (h : Determined [annex7Pending] s) (hne : s.share1991 ≠ s.shareLast) :
    GenuineConflictAt (lastCensus 0) (census1991 0) s :=
  conflict_with_margins h (by omega)

/-- Witness (illustrative shares, not census figures): the Ministry itself, a people with 300 per mille of the canton's population in 1991 and 50 in the last census. -/
def witness : Staffing := { unit := .ministryProper, share1991 := 300, shareLast := 50 }

/-- The Ministry fills posts while Annex 7 is not fully implemented. Its composition is to match the last census (čl. 5) and that of 1991 (Constitution čl. IV.5); no composition does both. -/
theorem conflict (h : Determined [annex7Pending] witness) : GenuineConflict (lastCensus 0) (census1991 0) :=
  ⟨witness, conflict_of_shares_ne h (by decide)⟩

/-- The pair is genuine whatever the dates of the two texts. -/
theorem conflict_any_dates (h : Determined [annex7Pending] witness) (d e : Nat) :
    GenuineConflict { lastCensus 0 with enacted := d } { census1991 0 with enacted := e } :=
  ⟨witness, collide (v := 0) (w := 0) h (by decide), unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The Constitution is the norm to apply (rank; čl. IX.2). -/
theorem constitution_prevails (h : Determined [annex7Pending] witness) : Prevails (census1991 0) (lastCensus 0) witness :=
  have hc := (conflict_of_shares_ne h (by decide)).1
  (superior_beats_posterior (a := census1991 0) (b := lastCensus 0) rfl (by decide) (fun h => h) (fun h => h) hc.2.1 hc.1).2

/-- Control: where a people's share is the same in both censuses, one composition meets both norms. -/
theorem no_collision_equal_shares (s : Staffing) (h : s.share1991 = s.shareLast) : ¬ Collide (lastCensus 0) (census1991 0) s :=
  fun ⟨_, _, hc⟩ => hc s.shareLast ⟨⟨Nat.le_refl _, Nat.le_refl _⟩, by
    show Within 0 s.shareLast s.share1991
    unfold Within; omega⟩

end BihLaw.Findings.Bih3468
