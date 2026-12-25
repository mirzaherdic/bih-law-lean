import BihLaw.Defeasible

/-!
# BIH-2113 (rejected): information from an asylum procedure in the public interest: may be published (state Zakon o slobodi pristupa informacijama čl. 20 st. 1) against its confidentiality (state Zakon o azilu čl. 17 st. 1)

Formalized in MH-1556, on the line of BIH-1764 (MH-1277), which read the same čl. 20 st. 1 against the law on classified information.

Zakon o slobodi pristupa informacijama na nivou institucija Bosne i Hercegovine (ZOSPI; Službeni glasnik BiH 61/23).
* Čl. 20 st. 1: 'Institucija BiH može objaviti traženu informaciju, bez obzira na utvrđeni izuzetak propisan ovim zakonom, ako je to opravdano javnim interesom …'
* Čl. 19 st. 2: 'Pristup informacijama može se ograničiti s ciljem zaštite privatnosti fizičkih lica, zaštite ličnih podataka korisnika i trećih lica, u skladu sa zakonom kojim se uređuje zaštita ličnih podataka.'
* Čl. 6 st. 4: the institutions must act by the regulations on personal data.
* Čl. 2 st. 2 takes out of the act only information kept secret under 'posebnim propisima kojima se uređuje oblast tajnih podataka'. The asylum law is not such a regulation. Čl. 2 st. 1 leaves out only the parties to a procedure.

Zakon o azilu (ZA; Službeni glasnik BiH 11/16, 16/16), in force 27. 2. 2016.
* Čl. 17 st. 1: 'U postupcima azila javnost je isključena. Informacije do kojih se u postupcima dođe smatraju se povjerljivim. Informacije o strancu koji iskaže namjeru za podnošenje zahtjeva za azil,
  tražitelju azila, izbjeglici ili strancu pod supsidijarnom i privremenom zaštitom neće se odavati zemlji porijekla ili trećoj strani bez prethodne saglasnosti lica na koje se odnose.'
* Čl. 17 st. 3: the law on personal data applies to every access to the personal data of these persons.

**If the two collide, the later law prevails.** Both are state laws, and neither names the other. ZOSPI is of 2023, the asylum law of 2016. *Lex specialis* does not point back. The secrecy rule is
the narrower one in its subject, but the wider one in the disclosures it forbids: it also covers one that nobody requested and one that no public interest justifies, while čl. 20 st. 1 needs a
request, an established exception and a prevailing public interest. The conditions cross, so *lex posterior* alone orders the two (`settled`, `not_genuine`).
The law on the protection of personal data, to which both laws refer, is not in the corpus. It may forbid the publication by itself; that would be a question between that law and ZOSPI, not this pair.

**If čl. 20 lifts only the exceptions of its own act, they do not collide.** It speaks of an exception 'propisan ovim zakonom'. On that reading it leaves a duty of secrecy of another law standing,
and gives no permission where that duty holds (`not_genuine_if_own_exceptions_only`). For asylum this reading is strong: ZOSPI has no exception for the asylum procedure, only the general one for privacy, and nothing in it speaks of the secrecy of čl. 17.

**What the rejection rests on.** Which of the two readings is right decides whether the information may be published; that is a question of interpretation. A genuine conflict needs a third
one: that the secrecy rule is special for its subject, compared only among the requests čl. 20 st. 1 reaches. Then an earlier special law would stand against a later general one
(`conflict_if_compared_by_subject`). It is not taken, because it writes the conditions of čl. 20 st. 1 into the other law, which does not have them.
-/

namespace BihLaw.Findings.Bih2113

open BihLaw

/-- Information at a state institution and a possible disclosure of it to a person outside. -/
structure Disclosure where
  /-- information on an alien who seeks, has sought or enjoys asylum, subsidiary or temporary protection, to a third party (ZA čl. 17 st. 1) -/
  asylumData : Bool
  /-- the person has agreed beforehand (ZA čl. 17 st. 1) -/
  consent : Bool
  /-- it was requested and an exception of ZOSPI established (čl. 19, čl. 20 st. 1) -/
  exceptionFound : Bool
  deriving DecidableEq, Repr

/-- Conduct: the information is published. -/
abbrev Published := Bool

def zospi (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o slobodi pristupa informacijama na nivou institucija Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 61/23", article }

def other (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o azilu",
    gazette := "Službeni glasnik BiH 11/16, 16/16", article }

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

/-- ZA čl. 17 st. 1 (quoted above). Condition: information on such a person, to a third party. Exception: 'bez prethodne saglasnosti lica'. -/
def secrecy : Norm Disclosure Published :=
  { source := other "čl. 17 st. 1"
    enacted := 20160227
    scope := fun d => d.asylumData = true
    exceptions := [{ source := other "čl. 17 st. 1", holds := fun d => d.consent = true }]
    deontic := .duty fun _ c => c = false }

/-- A journalist asks for information from the procedure of one asylum seeker, who does not agree; the case points to neglect of duty. -/
def witness : Disclosure := ⟨true, false, true⟩

/-- As worded, the two collide there. -/
theorem collide {date : Nat} (h : publicInterest.Holds witness) : Collide (publish date []) secrecy witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, h⟩, ⟨rfl, ?_⟩, true, rfl, fun h => Bool.noConfusion h⟩
  intro e he
  rw [List.mem_singleton.1 he]
  exact fun h => Bool.noConfusion h

/-- **The rejection**: the later law prevails, and the secrecy rule is not the narrower one, since it also forbids a disclosure without a request. -/
theorem settled {date : Nat} (hd : 20160227 < date) : Settled (publish date []) secrecy := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by simp [publish, secrecy, zospi, other], by decide, hd⟩, ?_⟩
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

theorem not_genuine {date : Nat} (hd : 20160227 < date) : ¬ GenuineConflict (publish date []) secrecy :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl (settled hd)) h

/-! ## The other readings -/

/-- Čl. 20 st. 1 sets aside an exception 'propisan ovim zakonom' only: where another law forbids the disclosure, it gives no permission. -/
def otherLawForbids : Exception Disclosure :=
  { source := zospi "čl. 20 st. 1", holds := fun d => d.asylumData = true }

theorem not_genuine_if_own_exceptions_only (date : Nat) : ¬ GenuineConflict (publish date [otherLawForbids]) secrecy :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inl ⟨otherLawForbids, List.mem_singleton.2 rfl, h.1.2.1.1⟩) h

/-- The secrecy rule compared only among the requests čl. 20 st. 1 reaches (**not** the reading taken). -/
def secrecyBySubject (date : Nat) : Norm Disclosure Published :=
  { secrecy with scope := fun d => d.asylumData = true ∧ (publish date []).scope d }

/-- A request for other information, with an exception and a public interest. -/
def elsewhere : Disclosure := { witness with asylumData := false }

theorem conflict_if_compared_by_subject {date : Nat} (hd : 20160227 < date)
    (h₁ : publicInterest.Holds witness) (h₂ : publicInterest.Holds elsewhere) :
    GenuineConflict (publish date []) (secrecyBySubject date) := by
  have hc := collide (date := date) h₁
  refine ⟨witness, ⟨hc.1, ⟨⟨rfl, rfl, h₁⟩, hc.2.1.2⟩, hc.2.2⟩, ?_⟩
  exact (unsettled_specialis_posterior (a := secrecyBySubject date) (b := publish date [])
    ⟨rfl, rfl, fun _ h => h.2, elsewhere, ⟨rfl, h₂⟩, fun h => Bool.noConfusion h.1⟩
    ⟨rfl, rfl, by simp [publish, secrecyBySubject, secrecy, zospi, other], by simp [secrecyBySubject, secrecy], hd⟩).symm

end BihLaw.Findings.Bih2113
