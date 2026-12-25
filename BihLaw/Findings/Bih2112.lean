import BihLaw.Defeasible

/-!
# BIH-2112 (rejected): tax data in the public interest: may be published (state Zakon o slobodi pristupa informacijama čl. 20 st. 1) against the tax secret (state Zakon o postupku indirektnog oporezivanja čl. 52 st. 1)

Formalized in MH-1556, on the line of BIH-1764 (MH-1277), which read the same čl. 20 st. 1 against the law on classified information.

Zakon o slobodi pristupa informacijama na nivou institucija Bosne i Hercegovine (ZOSPI; Službeni glasnik BiH 61/23).
* Čl. 20 st. 1: 'Institucija BiH može objaviti traženu informaciju, bez obzira na utvrđeni izuzetak propisan ovim zakonom, ako je to opravdano javnim interesom …'
* Čl. 19 st. 7 tač. a: 'Institucija BiH može ograničiti pristup informaciji: … ako je informacija poreska tajna, shodno zakonu'.
* Čl. 2 st. 2 takes out of the act only information kept secret under 'posebnim propisima kojima se uređuje oblast tajnih podataka'. The tax procedure law is not such a regulation.

Zakon o postupku indirektnog oporezivanja (ZPIO; Službeni glasnik BiH 89/05, 100/13), čl. 52 as replaced by 100/13.
* St. 1: data the Indirect Taxation Authority obtains in carrying out obligations of indirect taxes 'posebno su povjerljivi … Podaci se ne mogu ustupiti ili objaviti bilo kojoj drugoj strani, osim u sljedećim
  slučajevima suradnje sa': courts, prosecutors, tax administrations and other public bodies (tač. a to j).
* St. 2: 'Izuzetno od stava (1) … ne smatra se posebno povjerljivim podatak o dospjelom a neplaćenom dugu'.

**If the two collide, the later law prevails.** Both are state laws, and neither names the other. ZOSPI is of 2023, čl. 52 of the ZPIO of 2013. *Lex specialis* does not point back. The secrecy rule is
the narrower one in its subject, but the wider one in the disclosures it forbids: it also covers one that nobody requested and one that no public interest justifies, while čl. 20 st. 1 needs a
request, an established exception and a prevailing public interest. The conditions cross, so *lex posterior* alone orders the two (`settled`, `not_genuine`).
Here the result also fits the text of the later law: it names the tax secret itself, 'shodno zakonu', as an exception, and lets the public interest override the exceptions.

**If čl. 20 lifts only the exceptions of its own act, they do not collide.** It speaks of an exception 'propisan ovim zakonom'. On that reading it leaves a duty of secrecy of another law standing,
and gives no permission where that duty holds (`not_genuine_if_own_exceptions_only`). For the tax secret this reading is the weaker one, because the exception of čl. 19 st. 7 tač. a is that secret itself.

**What the rejection rests on.** Which of the two readings is right decides whether the information may be published; that is a question of interpretation. A genuine conflict needs a third
one: that the secrecy rule is special for its subject, compared only among the requests čl. 20 st. 1 reaches. Then an earlier special law would stand against a later general one
(`conflict_if_compared_by_subject`). It is not taken, because it writes the conditions of čl. 20 st. 1 into the other law, which does not have them.
-/

namespace BihLaw.Findings.Bih2112

open BihLaw

/-- Information at a state institution and a possible disclosure of it to a person outside. -/
structure Disclosure where
  /-- data the Indirect Taxation Authority obtained in carrying out tax obligations, asked for by someone who is not on the list of ZPIO čl. 52 st. 1 -/
  taxData : Bool
  /-- a due and unpaid debt (ZPIO čl. 52 st. 2) -/
  overdueDebt : Bool
  /-- it was requested and an exception of ZOSPI established (čl. 19, čl. 20 st. 1) -/
  exceptionFound : Bool
  deriving DecidableEq, Repr

/-- Conduct: the information is published. -/
abbrev Published := Bool

def zospi (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o slobodi pristupa informacijama na nivou institucija Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 61/23", article }

def other (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o postupku indirektnog oporezivanja",
    gazette := "Službeni glasnik BiH 89/05, 100/13", article }

/-- The public interest of čl. 20 st. 1. -/
def publicInterest : OpenTerm Disclosure :=
  { term := "ako je to opravdano javnim interesom", source := zospi "čl. 20 st. 1",
    decidedBy := "the institution deciding on the request, under review by the appeals council and the court",
    why := "čl. 20 st. 2 lists circumstances to weigh, not a measure" }

/-- ZOSPI čl. 20 st. 1 (quoted above). Conditions: a request, an exception established, the public interest. `date`: the day ZOSPI entered into force (the eighth day after its publication in 2023). -/
def publish (date : Nat) (es : List (Exception Disclosure)) : Norm Disclosure Published :=
  { source := zospi "čl. 20 st. 1"
    enacted := date
    scope := fun d => d.exceptionFound = true ∧ publicInterest.Holds d
    exceptions := es
    deontic := .permission fun _ c => c = true }

/-- ZPIO čl. 52 st. 1 (quoted above). Condition: tax data, a recipient outside the list. Exception: st. 2. `since`: the day 100/13 entered into force (its exact day was not read; ZOSPI is ten years later). -/
def secrecy (since : Nat) : Norm Disclosure Published :=
  { source := other "čl. 52 st. 1"
    enacted := since
    scope := fun d => d.taxData = true
    exceptions := [{ source := other "čl. 52 st. 2", holds := fun d => d.overdueDebt = true }]
    deontic := .duty fun _ c => c = false }

/-- A journalist asks for data from a company's tax control that point to an abuse of office; they are no overdue debt. -/
def witness : Disclosure := ⟨true, false, true⟩

/-- As worded, the two collide there. -/
theorem collide {date since : Nat} (h : publicInterest.Holds witness) : Collide (publish date []) (secrecy since) witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, h⟩, ⟨rfl, ?_⟩, true, rfl, fun h => Bool.noConfusion h⟩
  intro e he
  rw [List.mem_singleton.1 he]
  exact fun h => Bool.noConfusion h

/-- **The rejection**: the later law prevails, and the secrecy rule is not the narrower one, since it also forbids a disclosure without a request. -/
theorem settled {date since : Nat} (hold : 0 < since) (hd : since < date) : Settled (publish date []) (secrecy since) := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by simp [publish, secrecy, zospi, other], hold, hd⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Bool.noConfusion (hp.2.2.1 { witness with exceptionFound := false } rfl).1
  | posterior => exact Nat.lt_asymm hd hp.2.2.2.2
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨_, h, _⟩ | h
    · exact absurd h (by simp [Rank.Above, publish, secrecy, zospi, other])
    · cases h
    · exact h
  | express => exact hp.elim id And.left

theorem not_genuine {date since : Nat} (hold : 0 < since) (hd : since < date) : ¬ GenuineConflict (publish date []) (secrecy since) :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl (settled hold hd)) h

/-! ## The other readings -/

/-- Čl. 20 st. 1 sets aside an exception 'propisan ovim zakonom' only: where another law forbids the disclosure, it gives no permission. -/
def otherLawForbids : Exception Disclosure :=
  { source := zospi "čl. 20 st. 1", holds := fun d => d.taxData = true }

theorem not_genuine_if_own_exceptions_only (date since : Nat) : ¬ GenuineConflict (publish date [otherLawForbids]) (secrecy since) :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inl ⟨otherLawForbids, List.mem_singleton.2 rfl, h.1.2.1.1⟩) h

/-- The secrecy rule compared only among the requests čl. 20 st. 1 reaches (**not** the reading taken). -/
def secrecyBySubject (date since : Nat) : Norm Disclosure Published :=
  { secrecy since with scope := fun d => d.taxData = true ∧ (publish date []).scope d }

/-- A request for other information, with an exception and a public interest. -/
def elsewhere : Disclosure := { witness with taxData := false }

theorem conflict_if_compared_by_subject {date since : Nat} (hold : 0 < since) (hd : since < date)
    (h₁ : publicInterest.Holds witness) (h₂ : publicInterest.Holds elsewhere) :
    GenuineConflict (publish date []) (secrecyBySubject date since) := by
  have hc := collide (date := date) (since := since) h₁
  refine ⟨witness, ⟨hc.1, ⟨⟨rfl, rfl, h₁⟩, hc.2.1.2⟩, hc.2.2⟩, ?_⟩
  exact (unsettled_specialis_posterior (a := secrecyBySubject date since) (b := publish date [])
    ⟨rfl, rfl, fun _ h => h.2, elsewhere, ⟨rfl, h₂⟩, fun h => Bool.noConfusion h.1⟩
    ⟨rfl, rfl, by simp [publish, secrecyBySubject, secrecy, zospi, other], hold, hd⟩).symm

end BihLaw.Findings.Bih2112
