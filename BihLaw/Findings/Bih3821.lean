import BihLaw.Defeasible

/-!
# BIH-3821: legal person that publicly presents a person in a humiliating way because of sex: 1.000 to 30.000 KM (state Zakon o ravnopravnosti spolova čl. 30 st. 1 tač. f) vs the ranges of čl. 19 of the state Zakon o zabrani diskriminacije

Formalized in MH-2482. Result: settled for the discrimination law.

**The gender equality law** ("ZRS"), čl. 30 st. 1 tač. f: 'Novčanom kaznom od 1.000 KM do 30.000 KM kaznit će se za prekršaj pravna osoba ako: … na uvredljiv, omalovažavajući ili
ponižavajući način predstavlja bilo koju osobu javno, s obzirom na spol.'

**The discrimination law** ("ZZD"), čl. 19 for a legal person that puts someone 'u nepovoljan položaj na osnovama nabrojanim u članu 2. … na način opisan u čl. 3. … i 4.':
* st. 1: 'od 1.500 KM do 5.000 KM';
* st. 4, 'propuštanjem da se postupi po preporuci Ombudsmena': 'od 2.500 KM do 6.500 KM';
* st. 5, 'propuštanjem da se postupi po nalogu suda': 'od 3.500 KM do 10.000 KM'.
Harassment (čl. 4 st. 1) is 'svako neželjeno ponašanje uzrokovano nekom od osnova … koje ima za cilj ili stvarno predstavlja povredu dostojanstva osobe i stvaranje …
ponižavajućeg ili uvredljivog okruženja'.

**Dates.** The fine of ZRS is of 16/03 (June 2003). The original law had it, with the same amounts, as čl. 28 item 6; the amending law 102/09 replaced čl. 27 (the criminal offence) and
left čl. 28 alone; the consolidation 32/10 only renumbered it. Both texts were read in the English translation of the OHR (`corpus/sources/state.md`, "Law on gender equality"). ZZD čl. 19 and
24 st. 1 are of 59/09 (published 28. 7. 2009, in force on the eighth day), not touched by 66/16. So the ZZD is the later law.

**Priority.** *Posterior* points to the ZZD. *Specialis* points to neither: a humiliating advertisement with a person who agreed to it falls under tač. f and is no unwanted conduct; harassment
because of religion falls only under the ZZD (`not_narrower`, `not_narrower_zzd`). The clause of čl. 24 st. 1 ('u postupcima po ovom zakonu, primjenjivat će se ovaj zakon') points to the
ZZD too; that it reaches misdemeanour proceedings is an inference (čl. 7 st. 2 tač. j, čl. 15 st. 8), and the result stands without it (`settled_with`).

**Controls.** Were the fine of 102/09, date and clause would point opposite ways (`genuine_if_later`). Were every case of tač. f also a case of čl. 19, *specialis* would point back
(`genuine_if_narrower`). Were there two misdemeanours, nothing would collide (`no_collision_if_two`).

Amounts are in KM. The witness has no mitigating circumstances.
-/

namespace BihLaw.Findings.Bih3821

/-- One act of a legal person towards a person. -/
structure Case where
  /-- insulting, belittling or humiliating presentation of a person, 'javno', 's obzirom na spol' (ZRS tač. f) -/
  humiliatingPublicPresentation : Bool
  /-- someone put in an unfavourable position on a ground of ZZD čl. 2 st. 1 in a way of čl. 3 or 4 (for harassment: unwanted, against dignity, a hostile environment) -/
  discriminated : Bool
  /-- by failing to follow a recommendation of the Ombudsman -/
  againstRecommendation : Bool
  /-- by failing to follow a court's order -/
  againstOrder : Bool
  deriving Repr

abbrev FineKM := Nat

def zrsSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o ravnopravnosti spolova u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 32/10 (consolidated text of 16/03 and 102/09)", article := "čl. 30 st. 1 tač. f" }

def zzdSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zabrani diskriminacije", gazette := "Službeni glasnik BiH 59/09, 66/16",
    article := "čl. 19 st. 1, 4 i 5" }

/-- ZRS čl. 30 st. 1 tač. f (quoted above), enacted on day `d`: the court may impose any fine of 1.000 to 30.000 KM. -/
def zrsFineOf (d : Nat) : Norm Case FineKM :=
  { source := zrsSource
    enacted := d
    scope := fun s => s.humiliatingPublicPresentation = true
    deontic := .permission fun _ f => 1000 ≤ f ∧ f ≤ 30000 }

/-- The fine with its own date, that of 16/03. -/
def zrsFine : Norm Case FineKM := zrsFineOf 20030624

/-- The paragraphs of ZZD čl. 19 that fine a legal person. -/
inductive Para where
  | st1 | st4 | st5
  deriving Repr, DecidableEq

/-- St. 4 and 5 are the graver forms and take their cases from st. 1. -/
def Para.covers : Para → Case → Prop
  | .st1, s => s.againstRecommendation = false ∧ s.againstOrder = false
  | .st4, s => s.againstRecommendation = true
  | .st5, s => s.againstOrder = true

def Para.low : Para → Nat
  | .st1 => 1500 | .st4 => 2500 | .st5 => 3500

def Para.high : Para → Nat
  | .st1 => 5000 | .st4 => 6500 | .st5 => 10000

/-- A paragraph of ZZD čl. 19 (quoted above), with any clause `ov` on priority: the fine must lie in its range. -/
def zzdFineWith (ov : Source → Prop) (p : Para) : Norm Case FineKM :=
  { source := zzdSource
    enacted := 20090805
    scope := fun s => s.discriminated = true ∧ p.covers s
    overrides := ov
    deontic := .duty fun _ f => p.low ≤ f ∧ f ≤ p.high }

/-- The clause of čl. 24 st. 1 ('u slučaju neusaglašenosti drugih zakona s ovim zakonom'). -/
def clause : Source → Prop := fun src => src.act ≠ "Zakon o zabrani diskriminacije"

def zzdFine (p : Para) : Norm Case FineKM := zzdFineWith clause p

/-- A television company mocks a named employee in a broadcast because she is a woman; she had objected, and at work she is met with ridicule. -/
def witness : Case := ⟨true, true, false, false⟩

/-- 20.000 KM is allowed by the ZRS and too high for the ZZD. -/
theorem collide : Collide zrsFine (zzdFine .st1) witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    20000, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

/-- An advertisement that humiliates a person who agreed to it is outside čl. 19. -/
theorem not_narrower (d : Nat) (ov : Source → Prop) (p : Para) : ¬ MoreSpecific (zrsFineOf d) (zzdFineWith ov p) :=
  not_moreSpecific_of (t := ⟨true, false, false, false⟩) rfl (fun h => Bool.noConfusion h.1)

/-- Harassment because of religion is outside tač. f. -/
theorem not_narrower_zzd (d : Nat) (ov : Source → Prop) (p : Para) : ¬ MoreSpecific (zzdFineWith ov p) (zrsFineOf d) := by
  refine not_moreSpecific_of (t := ⟨false, true, p == .st4, p == .st5⟩) ?_ (fun h => Bool.noConfusion h)
  cases p
  · exact ⟨rfl, rfl, rfl⟩
  · exact ⟨rfl, rfl⟩
  · exact ⟨rfl, rfl⟩

theorem other_act : zzdSource.act ≠ zrsSource.act := by decide

/-- No rule points to the ZRS. -/
theorem nothing_for_zrs (ov : Source → Prop) (p : Para) (β : Basis) : ¬ PrevailsBy β zrsFine (zzdFineWith ov p) := by
  intro h
  cases β with
  | specialis => exact not_narrower _ ov p h.2.2
  | posterior => exact absurd h.2.2.2.2 (by show ¬ 20090805 < 20030624; decide)
  | express => exact h.elim id (fun h => h.1)
  | superior =>
    rcases h.1 with h | h | h
    · exact Rank.above_ne h.2 rfl
    · exact Rank.noConfusion h.2.1
    · exact h

/-- The later discrimination law prevails, whatever its clause. -/
theorem settled_with (ov : Source → Prop) (p : Para) : Settled (zzdFineWith ov p) zrsFine :=
  ⟨⟨.posterior, rfl, rfl, rfl, other_act, by show 0 < 20030624; decide, by show 20030624 < 20090805; decide⟩,
    nothing_for_zrs ov p⟩

theorem settled (p : Para) : Settled (zzdFine p) zrsFine := settled_with _ p

theorem not_genuine (p : Para) : ¬ GenuineConflict zrsFine (zzdFine p) :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr (settled p)) h

/-! ## The readings not taken -/

/-- Had 102/09 (in force 6. 1. 2010) written the fine, the later date and the clause would point opposite ways. -/
theorem genuine_if_later : GenuineConflict (zrsFineOf 20100106) (zzdFine .st1) := by
  have hp : PrevailsBy .posterior (zrsFineOf 20100106) (zzdFine .st1) :=
    ⟨rfl, rfl, other_act.symm, by show 0 < 20090805; decide, by show 20090805 < 20100106; decide⟩
  have he : PrevailsBy .express (zzdFine .st1) (zrsFineOf 20100106) := Or.inr ⟨other_act.symm, rfl, rfl⟩
  exact ⟨witness, collide, fun h => h.2 .express he, fun h => h.2 .posterior hp⟩

/-- Tač. f read as reaching only acts that are also discrimination under ZZD čl. 19 st. 1. -/
def zrsFineNarrow : Norm Case FineKM :=
  { zrsFine with scope := fun s => s.humiliatingPublicPresentation = true ∧ (zzdFine .st1).scope s }

theorem genuine_if_narrower : GenuineConflict zrsFineNarrow (zzdFine .st1) := by
  have hs : PrevailsBy .specialis zrsFineNarrow (zzdFine .st1) :=
    ⟨rfl, rfl, fun _ h => h.2, ⟨false, true, false, false⟩, ⟨rfl, rfl, rfl⟩, fun h => Bool.noConfusion h.1⟩
  have hp : PrevailsBy .posterior (zzdFine .st1) zrsFineNarrow :=
    ⟨rfl, rfl, other_act, by show 0 < 20030624; decide, by show 20030624 < 20090805; decide⟩
  have hu := unsettled_specialis_posterior hs hp
  exact ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, collide.2.1, collide.2.2⟩, hu.1, hu.2⟩

/-- A fine fixed for one of two misdemeanours: that of the ZRS (`true`) or that of the ZZD (`false`). -/
structure Fixing where
  underZrs : Bool
  amount : FineKM
  deriving Repr

def zrsFineIfTwo : Norm Case Fixing :=
  { source := zrsSource, enacted := zrsFine.enacted, scope := zrsFine.scope
    deontic := .permission fun _ f => f.underZrs = true ∧ 1000 ≤ f.amount ∧ f.amount ≤ 30000 }

def zzdFineIfTwo (p : Para) : Norm Case Fixing :=
  { source := zzdSource, enacted := (zzdFine p).enacted, scope := (zzdFine p).scope
    deontic := .duty fun _ f => f.underZrs = false → p.low ≤ f.amount ∧ f.amount ≤ p.high }

theorem no_collision_if_two (p : Para) (s : Case) : ¬ Collide zrsFineIfTwo (zzdFineIfTwo p) s :=
  fun ⟨_, _, _, hf, hn⟩ => hn (fun h => Bool.noConfusion (hf.1.symm.trans h))

end BihLaw.Findings.Bih3821
