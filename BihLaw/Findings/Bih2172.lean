import BihLaw.Defeasible

/-!
# BIH-2172 (rejected): deletion of a suspended sentence a year after the probation time (Zakon o krivičnom postupku FBiH čl. 424) against the bars on deletion (FBiH Krivični zakon čl. 125 st. 4, 5 and 6)

Formalized in MH-1605. "KZ": Krivični zakon Federacije Bosne i Hercegovine, 36/03 to 58/25. "ZKP": Zakon o krivičnom postupku Federacije Bosne i
Hercegovine, 35/03 to 74/20.

* ZKP čl. 424: 'Ako uvjetna osuda ne bude opozvana ni poslije jedne godine od dana proteka vremena provjeravanja, sud će donijeti rješenje kojim se
  utvrđuje brisanje uvjetne osude.'
* KZ čl. 125 st. 4: a conviction to long-term prison and one for sexual abuse and exploitation of a child or trafficking to the detriment of a child 'se ne briše'.
* KZ čl. 125 st. 5: 'Osuda se ne može brisati iz kaznene evidencije dok traje krivični postupak za novo krivično djelo.'
* KZ čl. 125 st. 6: 'Osuda se ne može brisati iz kaznene evidencije dok traje primjena mjera sigurnosti niti dok oduzimanje imovinske koristi … nije
  potpuno izvršeno.'

**If čl. 424 orders deletion on its own condition, the KZ is the later rule and prevails** (`settled`). Čl. 424 is of 35/03, in force on 1 August 2003 (ZKP
čl. 459), and was never amended. 42/10 (čl. 36), published on 21 July 2010, replaced the whole of KZ čl. 125; 58/25 (čl. 24), published on
1 August 2025 and in force on the eighth day after, replaced st. 4. *Lex specialis* does not point back: čl. 424 covers only suspended sentences, but
also those no bar touches; the bars cover every kind of conviction (`crosses`).

**If čl. 424 only has the court establish a deletion that KZ čl. 125 has brought about, nothing collides** (`no_collision_if_declaratory`). Its words
('kojim se utvrđuje brisanje') suggest so: KZ čl. 125 st. 1 item b deletes a suspended sentence by force of law after the same year, and ZKP čl. 423 st. 1
uses the same verb ('da se utvrdi da je brisanje osude nastupilo po zakonu').

**The date matters for one bar.** Čl. 125 st. 6 of 36/03 already barred deletion while a security measure lasted. Between 1 August 2003 and 42/10 the two
rules had one date, and on the first reading of čl. 424 the conflict was genuine (`genuine_if_same_date`). The bar is dated by 42/10 because that law
enacted the article anew as a whole ('the act that wrote the provision', as in BIH-2165). The bar of st. 5, the one on proceeds in st. 6 and the present
st. 4 were not in the text of 36/03.
-/

namespace BihLaw.Findings.Bih2172

open BihLaw

/-- A conviction in the criminal record. -/
structure Conviction where
  /-- a suspended sentence -/
  suspended : Bool
  revoked : Bool
  /-- whole months since the probation time ended -/
  monthsSince : Nat
  /-- long-term prison, or an offence of KZ čl. 125 st. 4 against a child -/
  neverDeleted : Bool
  /-- proceedings for a new offence are running (st. 5) -/
  newProceedings : Bool
  /-- a security measure is still applied, or the taking of proceeds not fully carried out (st. 6) -/
  measureOrProceeds : Bool
  deriving DecidableEq, Repr

/-- Conduct: the conviction is deleted. -/
abbrev Deleted := Bool

/-- The condition of ZKP čl. 424. -/
def due (c : Conviction) : Prop := c.suspended = true ∧ c.revoked = false ∧ 12 ≤ c.monthsSince

/-- ZKP čl. 424 (quoted above), with its own condition only: a suspended sentence not revoked a year after the probation time. `extra`: a further
condition a reading adds. -/
def establish (extra : Conviction → Prop) : Norm Conviction Deleted :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20",
                article := "čl. 424" }
    enacted := 20030801
    scope := fun c => due c ∧ extra c
    deontic := .duty fun _ x => x = true }

/-- The three bars of KZ čl. 125. -/
inductive Paragraph where
  | st4 | st5 | st6
  deriving DecidableEq, Repr

/-- The condition of each bar. None asks for the kind of sentence. -/
def Paragraph.holds : Paragraph → Conviction → Bool
  | .st4, c => c.neverDeleted
  | .st5, c => c.newProceedings
  | .st6, c => c.measureOrProceeds

/-- KZ čl. 125 st. 4, 5 or 6 (quoted above): no deletion while its condition holds. `d`: the day the act that wrote it entered into force. -/
def bar (p : Paragraph) (d : Nat) : Norm Conviction Deleted :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25",
                article := match p with | .st4 => "čl. 125 st. 4" | .st5 => "čl. 125 st. 5" | .st6 => "čl. 125 st. 6" }
    enacted := d
    scope := fun c => p.holds c = true
    deontic := .duty fun _ x => x = false }

/-- Čl. 424 read by its own words: no further condition. -/
def ownWords : Conviction → Prop := fun _ => True

/-- Two years of probation passed a year ago, not revoked; an eight-year ban on an occupation still runs (KZ čl. 62 st. 6, čl. 76 st. 2), new
proceedings are pending, and the offence is one of st. 4. Each bar is tested on its own condition. -/
def barred : Conviction :=
  { suspended := true, revoked := false, monthsSince := 12, neverDeleted := true, newProceedings := true, measureOrProceeds := true }

/-- The same sentence with no bar. -/
def free : Conviction := { barred with neverDeleted := false, newProceedings := false, measureOrProceeds := false }

/-- An unsuspended sentence with every bar. -/
def prison : Conviction := { barred with suspended := false }

/-- On its own words čl. 424 collides with each bar. -/
theorem collide (p : Paragraph) (d : Nat) : Collide (establish ownWords) (bar p d) barred :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, by decide⟩, trivial⟩, Norm.applies_of_no_exceptions rfl (by cases p <;> rfl),
    fun _ h => Bool.noConfusion (h.1.symm.trans h.2)⟩

theorem free_not_barred (p : Paragraph) : p.holds free ≠ true := by cases p <;> decide

/-- Neither rule is the narrower one. -/
theorem crosses (p : Paragraph) (d : Nat) :
    ¬ MoreSpecific (establish ownWords) (bar p d) ∧ ¬ MoreSpecific (bar p d) (establish ownWords) :=
  ⟨not_moreSpecific_of (t := free) ⟨⟨rfl, rfl, by decide⟩, trivial⟩ (free_not_barred p),
    not_moreSpecific_of (t := prison) (by cases p <;> rfl) (fun h => Bool.noConfusion h.1.1)⟩

theorem acts_differ (p : Paragraph) (d : Nat) : (bar p d).source.act ≠ (establish ownWords).source.act := by
  show "Krivični zakon Federacije Bosne i Hercegovine" ≠ "Zakon o krivičnom postupku Federacije Bosne i Hercegovine"
  decide

/-- Each bar prevails over čl. 424 as the later rule. `h` holds for 42/10 (not in force before its publication, 21 July 2010) and for 58/25. -/
theorem settled (p : Paragraph) (d : Nat) (h : 20100721 ≤ d) : Settled (bar p d) (establish ownWords) := by
  have hlt : 20030801 < d := Nat.lt_of_lt_of_le (by decide) h
  refine ⟨⟨.posterior, rfl, rfl, rfl, acts_differ p d, (by decide : 0 < 20030801), hlt⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact (crosses p d).1 hp.2.2
  | posterior => exact Nat.lt_asymm hlt hp.2.2.2.2
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | h | h
    · exact Nat.lt_irrefl _ h
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express => exact hp.elim id (fun h => h.1)

/-- The rejection. -/
theorem not_genuine (p : Paragraph) (d : Nat) (h : 20100721 ≤ d) : ¬ GenuineConflict (establish ownWords) (bar p d) :=
  fun ⟨_, hg⟩ => not_genuine_of_settled (Or.inr (settled p d h)) hg

/-- Čl. 424 read as establishing a deletion that no bar of KZ čl. 125 prevents: no situation has a collision, whatever the dates. -/
theorem no_collision_if_declaratory (p : Paragraph) (d : Nat) (c : Conviction) :
    ¬ Collide (establish fun c => ∀ q : Paragraph, q.holds c = false) (bar p d) c :=
  fun h => Bool.noConfusion ((h.1.1.2 p).symm.trans h.2.1.1)

/-- Control: with one date for both laws, as for the security measures from 2003 until 42/10, no rule would decide. -/
theorem genuine_if_same_date (p : Paragraph) : GenuineConflict (establish ownWords) (bar p 20030801) := by
  have key : ∀ {x y : Norm Conviction Deleted}, ¬ MoreSpecific x y → x.enacted = y.enacted → (∀ s, ¬ x.overrides s) →
      (∀ s, ¬ y.yields s) → ¬ Settled x y := by
    intro x y hs he ho hy ⟨⟨β, hr, hp⟩, _⟩
    cases β with
    | specialis => exact hs hp.2.2
    | posterior => exact Nat.lt_irrefl _ (he ▸ hp.2.2.2.2)
    | superior => cases hr
    | express => exact hp.elim (hy _) (fun h => ho _ h.1)
  exact ⟨barred, collide p _, key (crosses p _).1 rfl (fun _ h => h) (fun _ h => h),
    key (crosses p _).2 rfl (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih2172
