import BihLaw.Defeasible

/-!
# BIH-3696 (rejected): Brčko, a member's loan in place of capital: not repaid in bankruptcy (Zakon o preduzećima čl. 366 st. 1) vs a lower-ranked claim (Zakon o stečaju čl. 93 st. 1 tač. e, st. 2)

Rejected in MH-2448: settled by *lex posterior*.

* Zakon o preduzećima čl. 366 st. 1 (limited liability company): 'Član koji je dao zajam društvu u vrijeme kada bi članovi kao dobri privrednici
  morali izvršiti dodatnu uplatu kapitala umjesto zajma, nema pravo na povrat zajma u postupku stečaja ili prinudnog poravnanja.'
* Zakon o stečaju čl. 93 st. 1: 'Povjerioci nižeg isplatnog reda su povjerioci koji imaju potraživanja po sljedećim osnovama: … e) potraživanja koja
  se odnose na povrat zajma kojim se nadoknadio kapital nekog člana društva, odnosno na povrat zajma koji je dalo treće lice, a za koje je član
  društva dao obezbjeđenje ili potraživanja koja su s tim izjednačena, u smislu zakona kojim se uređuju privredna društva'; st. 2: 'Nakon potpunog
  namirenja povjerilaca višeg i opšteg isplatnog reda, na poseban poziv suda, srazmjerno se namiruju povjerioci nižeg isplatnog reda.'

The later law takes up the very claim of the earlier one: a member's loan in place of capital, 'u smislu zakona kojim se uređuju privredna društva'.
The company law of the District knows such loans only in čl. 366 (with čl. 367), for the limited liability company. Read so, the two rules have the
same conditions, neither is special, and the later one prevails. That the words 'u smislu zakona' reach the whole item, and not only its last
limb ('potraživanja koja su s tim izjednačena'), is an inference. If tač. e is read by čl. 143 st. 1 of the bankruptcy law instead, for a member of any
company, čl. 366 is narrower and earlier and the conflict genuine (`genuine_if_every_company`). The reference is not read as handing
the whole question back to čl. 366: then the item would rank a member's claim that does not exist.
-/

namespace BihLaw.Findings.Bih3696

/-- *Lex posterior* settles two laws of the District when the earlier one is not the narrower and no clause orders them
(as `Bih3555.settled_of_later` for state laws). -/
theorem settled_of_later {S C : Type} {a b : Norm S C} (hj : a.source.jurisdiction = .brcko) (hr : a.source.rank = .law)
    (hpost : PrevailsBy .posterior a b) (hspec : ¬ MoreSpecific b a) (hya : ∀ src, ¬ a.yields src)
    (hob : ∀ src, ¬ b.overrides src) (hout : ∀ src, ¬ b.outranks src) : Settled a b := by
  refine ⟨⟨.posterior, rfl, hpost⟩, fun β h => ?_⟩
  have hj' : b.source.jurisdiction = .brcko := hpost.1.symm.trans hj
  have hr' : b.source.rank = .law := hpost.2.1.symm.trans hr
  cases β with
  | specialis => exact hspec h.2.2
  | posterior => exact Nat.lt_asymm h.2.2.2.2 hpost.2.2.2.2
  | superior =>
    rcases h.1 with ⟨_, h⟩ | ⟨h, _, _⟩ | h
    · rw [hr, hr'] at h; exact absurd h (by decide)
    · rw [hj'] at h; cases h
    · exact hout _ h
  | express =>
    rcases h with h | h
    · exact hya _ h
    · exact hob _ h.1

/-- A loan of a member to a company, claimed in bankruptcy or compulsory settlement; amounts in KM. Čl. 366 st. 1 describes the loan by what prudent owners would have done, čl. 143
st. 1 of the bankruptcy law by the company's crisis; both are taken as one fact, `inPlaceOfCapital`. -/
structure Loan where
  /-- The company is a limited liability company. -/
  limitedLiability : Bool
  inPlaceOfCapital : Bool
  /-- The claim is made in bankruptcy proceedings. -/
  bankruptcy : Bool
  lent : Nat
  /-- What falls on this claim after the higher ranks are paid in full (0 if nothing is left). -/
  share : Nat
  deriving Repr, DecidableEq

def companyLaw (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o preduzećima Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 49/11, 11/20", article }

def bankruptcyLaw (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o stečaju",
    gazette := "Službeni glasnik Brčko distrikta BiH 18/25 (prečišćeni tekst: 16/19, 29/20, 16/22, 13/25)", article }

/-- Čl. 366 st. 1 (quoted above). Conditions encoded: a member of a limited liability company; a loan in place of capital; bankruptcy (compulsory
settlement, the article's other case, is not in the bankruptcy law and is left out on both sides). Dated by the day the consolidated text 49/11 was
established, the latest day possible; 11/20 did not touch the article. Compliant: nothing is repaid. -/
def noRepayment : Norm Loan Nat :=
  { source := companyLaw "čl. 366 st. 1"
    enacted := 20111129
    scope := fun l => l.limitedLiability = true ∧ l.inPlaceOfCapital = true ∧ l.bankruptcy = true
    deontic := .duty fun _ paid => paid = 0 }

/-- Čl. 93 st. 1 tač. e with st. 2 (quoted above), in force since 29 June 2019 (čl. 299). Conditions encoded: bankruptcy; a loan in place of capital in the
sense of the company law, so of a member of a limited liability company. Permitted: payment up to the loan and the share left for it. -/
def lowerRank : Norm Loan Nat :=
  { source := bankruptcyLaw "čl. 93 st. 1 tač. e, st. 2"
    enacted := 20190629
    scope := fun l => l.limitedLiability = true ∧ l.inPlaceOfCapital = true ∧ l.bankruptcy = true
    deontic := .permission fun l paid => paid ≤ l.lent ∧ paid ≤ l.share }

/-- 50,000 KM lent; 80,000 KM left for the lower ranks, where this is the only claim. -/
def witness : Loan :=
  { limitedLiability := true, inPlaceOfCapital := true, bankruptcy := true, lent := 50000, share := 80000 }

/-- The rules do collide: one lets 50,000 KM be paid, the other nothing. -/
theorem collide : Collide lowerRank noRepayment witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
   50000, ⟨by decide, by decide⟩, fun h : (50000 : Nat) = 0 => absurd h (by decide)⟩

theorem not_narrower : ¬ MoreSpecific noRepayment lowerRank :=
  fun ⟨_, _, h, hn⟩ => hn h

/-- The later bankruptcy law prevails. -/
theorem settled : Settled lowerRank noRepayment :=
  settled_of_later rfl rfl ⟨rfl, rfl, by decide, by decide, by decide⟩ not_narrower (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ¬ GenuineConflict lowerRank noRepayment :=
  fun ⟨_, h⟩ => not_genuine_of_settled (.inl settled) h

/-- Čl. 93 st. 1 tač. e read by čl. 143 st. 1, for a member of any company. -/
def lowerRankEveryCompany : Norm Loan Nat :=
  { lowerRank with scope := fun l => l.inPlaceOfCapital = true ∧ l.bankruptcy = true }

/-- Control, the reading not taken: čl. 366 is then the narrower and earlier rule and the conflict genuine. -/
theorem genuine_if_every_company : GenuineConflict lowerRankEveryCompany noRepayment :=
  ⟨witness,
   ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    50000, ⟨by decide, by decide⟩, fun h : (50000 : Nat) = 0 => absurd h (by decide)⟩,
   (unsettled_specialis_posterior (a := noRepayment) (b := lowerRankEveryCompany)
     ⟨rfl, rfl, fun _ h => h.2, { witness with limitedLiability := false }, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.1⟩
     ⟨rfl, rfl, by decide, by decide, by decide⟩).symm⟩

end BihLaw.Findings.Bih3696
