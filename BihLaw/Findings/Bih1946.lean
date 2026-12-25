import BihLaw.Defeasible

/-!
# BIH-1946: person born and entered in RS who lived in the Federation on 6. 4. 1992: Obrazac 2 (FBiH Uputstvo o načinu vođenja matičnih knjiga tač. 96) vs the data of čl. 22 st. 1 tač. 2 (FBiH Zakon o matičnim knjigama)

Proved in MH-1403. Zakon o matičnim knjigama (Službene novine Federacije BiH 37/12, 80/14); Uputstvo o načinu vođenja matičnih knjiga (51/13, 55/13,
82/13, 6/15; its points are cited as čl. N).

* Law čl. 22 st. 2 tač. 3: 'lica koja su rođena i upisana u matične knjige rođenih na teritoriji Republike Srpske a stiču državljanstvo Federacije u
  skladu sa Zakonom o državljanstvu Federacije.'
* Law čl. 22 st. 1 tač. 2: 'za lica iz tačke 3) upisuju se podaci: prezime, ime (djevojačko prezime), prezime i ime oca, prezime i ime (i djevojačko
  prezime) majke, …, bračno stanje, prezime i ime bračnog druga, …'. Tač. 1, for the persons of tač. 1 and 2: 'prezime, ime jednog roditelja i ime, …'.
* Uputstvo tač. 94 st. 1: the data of čl. 22 st. 1 tač. 1 go on 'Obrascu broj 2 i Obrascu broj 2A'. Tač. 95 st. 1: 'Podaci utvrđeni u članu 22. stav 1.
  tačka 2) Zakona upisuju se u matičnu knjigu državljana na Obrascu broj 2B.'
* Uputstvo tač. 96: 'U matičnu knjigu državljana (Obrazac broj 2) upisuju se i lica iz člana 40. stav 1. Zakona o državljanstvu Federacije BiH, a to znači
  lica rođena i upisana u matičnu knjigu rođenih na teritoriji Republike Srpske koja su na dan 6. 4. 1992. godine, kao i u momentu podnošenja zahtjeva za
  sticanje državljanstva Federacije, imala prebivalište na teritoriji Federacije.' St. 2: on a final decision of the cantonal ministry.

**Readings.**
(1) These persons 'acquire' the citizenship: tač. 96 itself speaks of 'sticanje', and so does čl. 32 st. 1 tač. b of the citizenship law 34/16 for the
persons of its čl. 47 st. 1, the successor of čl. 40 st. 1 of the former law.
(2) The witness is not a citizen of Republika Srpska, so čl. 22 st. 2 tač. 1 of the law (data of st. 1 tač. 1) does not cover him. This is the usual case:
the rulebook on entry of citizenship (85/16) čl. 23 asks these applicants to prove that they are in no citizens' book. The clash stays if the law's tač. 1
goes first for citizens of Republika Srpska (`genuine_if_point_one_first`).
(3) The missing data are entered in the fields of the form. If a note under 'Napomena' were enough, nothing would clash (`no_clash_if_remarks_suffice`);
not followed, because tač. 95 puts the data of tač. 2 on Obrazac 2B.
(4) The later rulebook 85/16 čl. 45 st. 3 enters the persons of čl. 27 st. 1 and čl. 47 st. 1 on 'Obrazac broj 2, odnosno … Obrazac broj 2B'. Read as 'the
first on 2, the second on 2B' it would displace tač. 96 (`settled_if_later_rulebook_assigns_2B`). Not followed: the same paragraph leaves the book to the
cantonal decision and has the entry made as 'u odredbama tačke 93. do 98. Uputstva', tač. 96 included.
-/

namespace BihLaw.Findings.Bih1946

open BihLaw

/-- A person whose Federation citizenship is to be entered in the special book of citizens (law čl. 21, 22). -/
structure Person where
  /-- born and entered in the birth register in Republika Srpska -/
  bornAndEnteredInRS : Bool
  /-- acquires Federation citizenship under the citizenship law, by a final decision -/
  acquires : Bool
  /-- residence in the Federation on 6. 4. 1992 -/
  residentIn1992 : Bool
  /-- residence in the Federation when the request is made -/
  residentAtRequest : Bool
  /-- a citizen of Republika Srpska (law čl. 22 st. 2 tač. 1) -/
  citizenOfRS : Bool
  deriving DecidableEq, Repr

/-- The two sets of data of law čl. 22 st. 1. -/
inductive Data where
  | point1
  | point2
  deriving DecidableEq, Repr

/-- The forms of the book of citizens. -/
inductive Form where
  | two
  | twoA
  | twoB
  deriving DecidableEq, Repr

/-- Uputstvo tač. 94 and 95: which set of data each form takes. -/
def Form.data : Form → Data
  | .two => .point1
  | .twoA => .point1
  | .twoB => .point2

/-- The one entry of the person (law čl. 51 lets only one stand). -/
structure Entry where
  form : Form
  /-- the data the form has no field for are written under 'Napomena' -/
  restInRemarks : Bool
  deriving DecidableEq, Repr

def law (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o matičnim knjigama", gazette := "Službene novine Federacije BiH 37/12, 80/14", article }

def instruction (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Uputstvo o načinu vođenja matičnih knjiga",
    gazette := "Službene novine Federacije BiH 51/13, 55/13, 82/13, 6/15", article }

/-- Uputstvo tač. 96 (quoted above). Conditions: born and entered in Republika Srpska, resident in the Federation on both dates, citizenship acquired by a
final decision. The entry is made on Obrazac 2. In force from 4. 7. 2013 (the day after 51/13 was published). -/
def formTwo : Norm Person Entry :=
  { source := instruction "čl. 96 st. 1"
    enacted := 20130704
    scope := fun p => p.bornAndEnteredInRS = true ∧ p.acquires = true ∧ p.residentIn1992 = true ∧ p.residentAtRequest = true
    deontic := .duty fun _ e => e.form = .two }

/-- Law čl. 22 st. 1 tač. 2 with st. 2 tač. 3 (quoted above). Conditions: born and entered in Republika Srpska, acquires Federation citizenship. The entry
holds the data of tač. 2. -/
def fullData : Norm Person Entry :=
  { source := law "čl. 22 st. 1 tač. 2"
    scope := fun p => p.bornAndEnteredInRS = true ∧ p.acquires = true
    deontic := .duty fun _ e => e.form.data = .point2 }

/-- Born and entered in Banja Luka, resident in Sarajevo in 1992 and now, in no citizens' book of Republika Srpska. -/
def witness : Person := ⟨true, true, true, true, false⟩

/-- Witness: the person above, whose citizenship the cantonal ministry has recognised by a final decision. The instruction wants the entry on Obrazac 2, which
takes the data of tač. 1; the law wants both parents and the marriage entered. A bylaw against its law is never settled. -/
theorem conflict : GenuineConflict formTwo fullData :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      fun e h => by
        have h1 : e.form = .two := h.1
        have h2 : e.form.data = .point2 := h.2
        rw [h1] at h2; cases h2⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Reading (2): for a citizen of Republika Srpska the law's tač. 1 goes first. -/
def fullDataUnlessPointOne : Norm Person Entry :=
  { fullData with exceptions := [{ source := law "čl. 22 st. 2 tač. 1", holds := fun p => p.citizenOfRS = true }] }

theorem genuine_if_point_one_first : GenuineConflict formTwo fullDataUnlessPointOne :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, ⟨⟨rfl, rfl⟩, by simp [fullDataUnlessPointOne, witness]⟩,
      fun e h => by
        have h1 : e.form = .two := h.1
        have h2 : e.form.data = .point2 := h.2
        rw [h1] at h2; cases h2⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Reading (3), not followed: the law is met when the missing data stand under 'Napomena'. -/
def fullDataOrRemarks : Norm Person Entry :=
  { fullData with deontic := .duty fun _ e => e.form.data = .point2 ∨ e.restInRemarks = true }

theorem no_clash_if_remarks_suffice (p : Person) : ¬ Collide formTwo fullDataOrRemarks p :=
  fun h => h.2.2 ⟨.two, true⟩ ⟨rfl, Or.inr rfl⟩

def rulebook : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o postupku, dokaznim sredstvima i načinu upisa državljanstva Federacije Bosne i Hercegovine u matičnu knjigu rođenih i matičnu knjigu državljana",
    gazette := "Službene novine Federacije BiH 85/16, 38/22, 26/25", article := "čl. 45 st. 3" }

/-- Reading (4), not followed: čl. 45 st. 3 of the later rulebook puts these same persons on Obrazac 2B. In force from 29. 10. 2016. -/
def laterRulebook : Norm Person Entry :=
  { source := rulebook
    enacted := 20161029
    scope := formTwo.scope
    deontic := .duty fun _ e => e.form = .twoB }

theorem settled_if_later_rulebook_assigns_2B : Settled laterRulebook formTwo := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact h.2.2.2.elim fun t ⟨ha, hb⟩ => hb ha
  | posterior => exact absurd h.2.2.2.2 (by decide)
  | superior =>
    rcases h.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact absurd h.1 (by decide)
    · exact h
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih1946
