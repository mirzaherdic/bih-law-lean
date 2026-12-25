import BihLaw.Findings.Bih2184

/-!
# BIH-2218: a person convicted of a listed offence may not found a bank, even with a small holding, by a decision of the Banking Agency and without a limit of time or sanction (Odluka o uslovima i postupku za izdavanje dozvole za rad banke čl. 14 st. 3 tač. c) vs legal consequences of a conviction only by law, never after a fine or a suspended sentence and for at most ten years (Krivični zakon čl. 117 st. 3, čl. 117 st. 2, čl. 119 st. 2)

Formalized in MH-1603, with the shared model of BIH-1792 (`BihLaw/Findings/Bih1792.lean`: Krivični zakon, KZ, čl. 117–121 and 125, quoted there, the situation type,
the questions whether such a bar is a legal consequence of the conviction and whether it ends with the deletion).

**The bylaw.** Odluka o uslovima i postupku za izdavanje, odbijanje izdavanja i ukidanje dozvole za rad banke, Službene novine Federacije BiH 90/17 (22. 11. 2017), in
force on the eighth day after publication (čl. 18), 30. 11. 2017; the Agency's PDF, not compared with the gazette.
* čl. 14 st. 1 tač. c: 'Agencija će odbiti zahtjev za izdavanje dozvole za rad banke ako: … postoji nedostatak povjerenja u nekog od osnivača'.
* čl. 14 st. 3 tač. c: 'Smatra se da postoji nedostatak povjerenja u nekog od osnivača ako: … je osuđivan za krivična djela iz oblasti poreza i carina, finansija,
  tržišta kapitala, pranja novca i finansiranja terorističkih aktivnosti.' For members of the boards st. 4 tač. c limits the same ground to five years.
* čl. 13 st. 4 lets the Agency judge in each case whether a founder is a person of confidence; čl. 14 st. 3 takes that judgment away after a conviction ('Smatra se').
* čl. 14 st. 5 allows exceptions for candidates for the boards only. čl. 3 st. 2: natural persons can be founders.

**A legal consequence.** KZ čl. 118 st. 2 tač. c names the 'zabrana sticanja dozvola ili odobrenja koja se izdaju odlukom organa vlasti'. Čl. 117 st. 3: 'Pravne
posljedice osude mogu se propisati samo zakonom i nastupaju po sili zakona kojim su propisane.'

**No law lays this bar down for every founder.** Zakon o bankama (27/17) asks for the suitability of significant shareholders and of those with a qualifying holding (čl. 10
st. 2 tač. d, e), which is 10 % or more or a significant influence (čl. 2 tač. i); for the acquirer of such a holding čl. 34 st. 1 tač. b makes a conviction for
economic and financial crime a ground of unsuitability. Its reasons for refusing a licence (čl. 13 st. 1) name no conviction and no want of confidence in a founder. Čl. 13
st. 2 ('Agencija detaljnije propisuje uslove za odbijanje zahtjeva') has the Agency detail the law's grounds; it is not read as a power to lay down consequences of a
conviction, which čl. 117 st. 3 keeps for the law itself. In favour of no conflict, a founder with a qualifying holding is taken out (`byBankingLaw`): there the law itself
may be read as laying the bar down, also as the later and special one. What is left are the founders with a small holding, for whom the law sets no condition of suitability.

**The witnesses.** After prison: money laundering, KZ čl. 272 st. 1, 'od šest mjeseci do pet godina'. After a fine: a false tax return, čl. 276, 'novčanom kaznom ili kaznom
zatvora do tri godine' (tax evasion, čl. 273, allows no fine). Founders that are legal persons are outside the situation type.

**What it rests on.** The case after prison stands whether or not the bar is a legal consequence: if it is, only a law could lay it down; if not, čl. 121 st. 1 leaves no third
kind of limit. The case after a fine rests on the bar being a legal consequence.

**Priority.** A bylaw against a law of the same legal order: *lex superior* tells which to apply (`law_prevails`) and does not settle the pair.
-/

namespace BihLaw.Findings.Bih2218

open BihLaw Bih1792 Bih2184

/-- A convicted natural person who founds a bank. -/
structure Founder where
  person : Case
  /-- The offence is one of taxes and customs, finance, the capital market, money laundering or the financing of terrorism (čl. 14 st. 3 tač. c). -/
  listed : Bool
  /-- The person will have a qualifying holding in the bank (Zakon o bankama čl. 2 tač. i). -/
  qualifyingHolding : Bool
  deriving Repr

/-- Where the Zakon o bankama itself may be read as barring a convicted founder (čl. 10 st. 2 tač. d, e, čl. 34 st. 1 tač. b). -/
def byBankingLaw : Exception Founder :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o bankama", gazette := "Službene novine Federacije BiH 27/17, 22/25, 59/26",
                article := "čl. 10 st. 2 tač. d, e, čl. 34 st. 1 tač. b" }
    holds := fun f => f.qualifyingHolding = true }

def securityMeasure : Exception Founder :=
  { source := bySecurityMeasure.source, holds := fun f => bySecurityMeasure.holds f.person }

/-- KZ čl. 121 st. 1 with čl. 117 st. 3 (quoted above). Conditions: a sentence of prison served, remitted or time-barred; the other conditions of the licence met.
Exceptions: a security measure; a bar the law itself lays down. A bar of a bylaw is no exception, at any time after the punishment. Allowed: granting the request. -/
def onlyByLaw : Norm Founder Decision :=
  { source := federalSource "čl. 117 st. 3, čl. 121 st. 1"
    enacted := 20030801
    scope := fun f => f.person.sanction.IsPrison ∧ (∃ t, f.person.monthsSince = some t) ∧ f.person.eligible = true
    exceptions := [securityMeasure, byBankingLaw]
    deontic := .permission fun _ d => d = .accept }

/-- KZ čl. 117 st. 2. Conditions: a fine, an admonition, a suspended sentence or a remitted punishment; the other conditions of the licence met. Exceptions: the same.
Allowed: granting the request. -/
def notAfterFine : Norm Founder Decision :=
  { source := federalSource "čl. 117 st. 2"
    enacted := 20030801
    scope := fun f => f.person.sanction.NoConsequence ∧ f.person.eligible = true
    exceptions := [securityMeasure, byBankingLaw]
    deontic := .permission fun _ d => d = .accept }

/-- Čl. 14 st. 3 tač. c with st. 1 tač. c (quoted above). Conditions: founder of a bank; convicted (a court admonition is left out) of a listed offence, the conviction not
deleted (KZ čl. 125 st. 7). Compliant: refusing the request. -/
def decision : Norm Founder Decision :=
  { source := { jurisdiction := .fbih, rank := .bylaw, act := "Odluka o uslovima i postupku za izdavanje, odbijanje izdavanja i ukidanje dozvole za rad banke",
                gazette := "Službene novine Federacije BiH 90/17", article := "čl. 14 st. 3 tač. c, st. 1 tač. c" }
    enacted := 20171130
    scope := fun f => f.person.post = .bankFounder ∧ Convicted f.person.sanction ∧ ¬ f.person.Deleted ∧ f.listed = true
    deontic := .duty fun _ d => d = .shutOut }

/-- Two years of prison for money laundering, served a year ago; five per cent of the bank's shares. -/
def witnessPrison : Founder :=
  { person := { post := .bankFounder, sanction := .prison 24, monthsSince := some 12, deletionBlocked := false, deletedByCourt := false,
                consequenceEndedByCourt := false, securityMeasure := false, eligible := true }
    listed := true, qualifyingHolding := false }

/-- A year after a sentence of two years the conviction is not deleted: čl. 125 st. 1 tač. d asks for five years. -/
theorem witnessPrison_not_deleted : ¬ witnessPrison.person.Deleted := by
  rintro ⟨_, t, ht, h⟩
  simp only [witnessPrison, Option.some.injEq] at ht
  subst ht
  rcases h with ⟨q, hq, hle⟩ | ⟨m, hm, hlt, hle, _⟩
  · simp [witnessPrison, deletionPeriod] at hq
    omega
  · omega

/-- The same person after eleven years, sentenced to six (`Bih1792.afterPrison`), for the case where even a law could bar no longer. -/
def witnessTenYears : Founder := ⟨afterPrison .bankFounder, true, false⟩

/-- A fine for a false tax return, paid a year ago; five per cent of the shares. -/
def witnessFine : Founder := ⟨afterFine .bankFounder, true, false⟩

/-- Neither exception holds for a founder with a small holding and no security measure. -/
theorem no_exception {f : Founder} (hs : f.person.securityMeasure = false) (hq : f.qualifyingHolding = false) :
    ∀ e ∈ [securityMeasure, byBankingLaw], ¬ e.holds f := by
  intro e he
  simp only [List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact fun h => Bool.false_ne_true (hs.symm.trans h)
  · exact fun h => Bool.false_ne_true (hq.symm.trans h)

/-- The witness in words: one of a bank's founders, taking five per cent of its shares, served two years of prison for money laundering a year ago; every other condition of
the licence is met. The decision has the Agency refuse the request. No law bars such a founder, and under KZ čl. 117 st. 3 only a law could, so by čl. 121 st. 1 they may
acquire the right. -/
theorem conflict : GenuineConflict onlyByLaw decision :=
  ⟨witnessPrison, ⟨⟨⟨trivial, ⟨12, rfl⟩, rfl⟩, no_exception rfl rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, by simp [Convicted, witnessPrison], witnessPrison_not_deleted, rfl⟩,
    .accept, rfl, fun h => Decision.noConfusion h⟩, unsettled_of_rank_ne (fun h => Rank.noConfusion h) id id⟩

/-- Eleven years after a sentence of six years, when under čl. 119 st. 2 not even a law could keep the bar up. -/
theorem conflict_after_ten_years : GenuineConflictAt onlyByLaw decision witnessTenYears :=
  ⟨⟨⟨⟨trivial, ⟨132, rfl⟩, rfl⟩, no_exception rfl rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, by simp [Convicted, witnessTenYears, afterPrison], afterPrison_not_deleted _, rfl⟩,
    .accept, rfl, fun h => Decision.noConfusion h⟩, unsettled_of_rank_ne (fun h => Rank.noConfusion h) id id⟩

/-- A founder fined for a false tax return a year ago: čl. 117 st. 2 lets no legal consequence follow a fine. -/
theorem conflict_after_fine : GenuineConflict notAfterFine decision :=
  ⟨witnessFine, ⟨⟨⟨trivial, rfl⟩, no_exception rfl rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, by simp [Convicted, witnessFine, afterFine], afterFine_not_deleted _, rfl⟩,
    .accept, rfl, fun h => Decision.noConfusion h⟩, unsettled_of_rank_ne (fun h => Rank.noConfusion h) id id⟩

/-- In the witness the law is the norm to apply: *lex superior*. -/
theorem law_prevails : Prevails onlyByLaw decision witnessPrison := by
  have ha : onlyByLaw.applies witnessPrison := ⟨⟨trivial, ⟨12, rfl⟩, rfl⟩, no_exception rfl rfl⟩
  have hb : decision.applies witnessPrison :=
    Norm.applies_of_no_exceptions rfl ⟨rfl, by simp [Convicted, witnessPrison], witnessPrison_not_deleted, rfl⟩
  exact (superior_beats_posterior (a := onlyByLaw) (b := decision) (show Jurisdiction.fbih = Jurisdiction.fbih from rfl)
    (show Rank.Above .law .bylaw by decide) id id ha hb).2

/-- No collision is claimed for a founder with a qualifying holding. -/
theorem no_collision_qualifying_holding {f : Founder} (h : f.qualifyingHolding = true) :
    ¬ Collide onlyByLaw decision f ∧ ¬ Collide notAfterFine decision f :=
  ⟨fun hc => hc.1.2 byBankingLaw (by simp [onlyByLaw]) h, fun hc => hc.1.2 byBankingLaw (by simp [notAfterFine]) h⟩

end BihLaw.Findings.Bih2218
