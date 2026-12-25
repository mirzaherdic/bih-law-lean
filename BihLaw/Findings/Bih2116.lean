import BihLaw.Defeasible

/-!
# BIH-2116 (rejected): the documentation of a medicine in the public interest: may be published (state Zakon o slobodi pristupa informacijama čl. 20 st. 1) against the official secret (state Zakon o lijekovima i medicinskim sredstvima čl. 35 st. 2)

Formalized in MH-1557, on the line of BIH-1764 and of BIH-2112 to BIH-2114 (MH-1556), which read the same čl. 20 st. 1 against other duties of secrecy.

Zakon o slobodi pristupa informacijama na nivou institucija Bosne i Hercegovine (ZOSPI; Službeni glasnik BiH 61/23).
* Čl. 20 st. 1: 'Institucija BiH može objaviti traženu informaciju, bez obzira na utvrđeni izuzetak propisan ovim zakonom, ako je to opravdano javnim interesom …'
* Čl. 19 st. 4 tač. d: access can be restricted where serious harm can be expected to 'komercijalnih i drugih ekonomskih interesa'. Čl. 20 st. 2 names 'opasnost po zdravlje' among the grounds of public interest.
* Čl. 2 st. 2 takes out of the act only information kept secret under 'posebnim propisima kojima se uređuje oblast tajnih podataka'. The medicines law is not such a regulation.

Zakon o lijekovima i medicinskim sredstvima (Službeni glasnik BiH 58/08).
* Čl. 35 st. 2: 'Zaprimljena dokumentacija smatra se službenom tajnom, osim sažetka glavnih karakteristika lijeka, uputstva za pacijenta i podataka s pakiranja lijeka.' Read as a ban on disclosure: čl. 13 st. 4 makes
  'povreda čuvanja tajnosti podataka' a breach of official duty.
* Čl. 16 st. 3 places the official secrets that the Expert Council determines under the freedom of information rules: 'smatrati službenom tajnom u skladu s propisima o slobodi pristupa informacijama BiH i entiteta'.

**If the two collide, the later law prevails.** Both are state laws, and neither names the other. ZOSPI is of 2023, the medicines law of 2008 (58/08, never amended). *Lex specialis* does not point back. The secrecy rule is the narrower one in its
subject, but the wider one in the disclosures it forbids: it also covers one that nobody requested and one that no public interest justifies, while čl. 20 st. 1 needs a request, an established exception and a
prevailing public interest. The conditions cross, so *lex posterior* alone orders the two (`settled`, `not_genuine`).

**If čl. 20 lifts only the exceptions of its own act, they do not collide.** It speaks of an exception 'propisan ovim zakonom'. On that reading it leaves a duty of secrecy of another law standing, and gives no
permission where that duty holds (`not_genuine_if_own_exceptions_only`).
For these data the reading is open: čl. 19 st. 4 tač. d protects commercial interests, but does not refer to the official secret of the medicines law. If 'službena tajna' were read as classified data, čl. 2 st. 2 would
take the documentation out of the act, and again nothing would collide.

**What the rejection rests on.** Which of the two readings is right decides whether the information may be published; that is a question of interpretation. A genuine conflict needs a third one: that the secrecy
rule is special for its subject, compared only among the requests čl. 20 st. 1 reaches (`conflict_if_compared_by_subject`). It is not taken, because it writes the conditions of čl. 20 st. 1 into the other law,
which does not have them.
-/

namespace BihLaw.Findings.Bih2116

open BihLaw

/-- Information at a state institution and a possible disclosure of it to a person outside. -/
structure Disclosure where
  /-- documentation received with an application for a marketing authorisation of a medicine (ZLMS čl. 35 st. 2) -/
  documentation : Bool
  /-- the summary of the characteristics, the leaflet or the data on the packaging (ZLMS čl. 35 st. 2) -/
  summaryLeafletPack : Bool
  /-- it was requested and an exception of ZOSPI established (čl. 19, čl. 20 st. 1) -/
  exceptionFound : Bool
  deriving DecidableEq, Repr

/-- Conduct: the information is disclosed. -/
abbrev Published := Bool

def zospi (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o slobodi pristupa informacijama na nivou institucija Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 61/23", article }

def other (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o lijekovima i medicinskim sredstvima",
    gazette := "Službeni glasnik BiH 58/08", article }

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

/-- ZLMS čl. 35 st. 2 (quoted above). Condition: documentation received with the application. Exception: 'osim sažetka …'. `since`: the day 58/08 entered into force (29. 7. 2008; the proof needs only that it is earlier than ZOSPI). -/
def secrecy (since : Nat) : Norm Disclosure Published :=
  { source := other "čl. 35 st. 2"
    enacted := since
    scope := fun d => d.documentation = true
    exceptions := [{ source := other "čl. 35 st. 2", holds := fun d => d.summaryLeafletPack = true }]
    deontic := .duty fun _ c => c = false }

/-- A patients' association asks for the results of trials filed with an application; they show a danger to health. -/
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
  | specialis => exact Bool.noConfusion ((hp.2.2.1 { witness with exceptionFound := false } rfl).1)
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
  { source := zospi "čl. 20 st. 1", holds := fun d => d.documentation = true }

theorem not_genuine_if_own_exceptions_only (date since : Nat) : ¬ GenuineConflict (publish date [otherLawForbids]) (secrecy since) :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inl ⟨otherLawForbids, List.mem_singleton.2 rfl, h.1.2.1.1⟩) h

/-- The secrecy rule compared only among the requests čl. 20 st. 1 reaches (**not** the reading taken). -/
def secrecyBySubject (date since : Nat) : Norm Disclosure Published :=
  { secrecy since with scope := fun d => d.documentation = true ∧ (publish date []).scope d }

/-- A request for other information, with an exception and a public interest. -/
def elsewhere : Disclosure := { witness with documentation := false }

theorem conflict_if_compared_by_subject {date since : Nat} (hold : 0 < since) (hd : since < date)
    (h₁ : publicInterest.Holds witness) (h₂ : publicInterest.Holds elsewhere) :
    GenuineConflict (publish date []) (secrecyBySubject date since) := by
  have hc := collide (date := date) (since := since) h₁
  refine ⟨witness, ⟨hc.1, ⟨⟨rfl, rfl, h₁⟩, hc.2.1.2⟩, hc.2.2⟩, ?_⟩
  exact (unsettled_specialis_posterior (a := secrecyBySubject date since) (b := publish date [])
    ⟨rfl, rfl, fun _ h => h.2, elsewhere, ⟨rfl, h₂⟩, fun h => Bool.noConfusion h.1⟩
    ⟨rfl, rfl, by simp [publish, secrecyBySubject, secrecy, zospi, other], hold, hd⟩).symm

end BihLaw.Findings.Bih2116
