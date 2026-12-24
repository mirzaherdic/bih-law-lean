import BihLaw.Defeasible

/-!
# BIH-1764 (rejected): publishing a classified document in the public interest (state Zakon o slobodi pristupa informacijama čl. 20 st. 1) against the duty to keep it secret (state Zakon o zaštiti tajnih podataka čl. 11 st. 1)

* Zakon o slobodi pristupa informacijama na nivou institucija Bosne i Hercegovine (ZOSPI; Službeni glasnik BiH 61/23) čl. 20 st. 1: 'Institucija
  BiH može objaviti traženu informaciju, bez obzira na utvrđeni izuzetak propisan ovim zakonom, ako je to opravdano javnim interesom …'
* ZOSPI čl. 2 st. 2: 'Odredbe ovog zakona ne primjenjuju se na informacije za koje postoji obaveza čuvanja tajnosti, u skladu s posebnim propisima
  kojima se uređuje oblast tajnih podataka.'
* Zakon o zaštiti tajnih podataka (ZTP; Službeni glasnik BiH 54/05, 12/09) čl. 11 st. 1: officials and employees with a legal power of access
  'imaju obavezu čuvati tajnim podatke sve do skidanja oznake tajnosti s njih'; st. 2 lays the same duty on others who lawfully come to the data.

Rejected in MH-1277. **Where the ZTP duty exists, ZOSPI čl. 2 st. 2 takes the document out of čl. 20.** The duty of čl. 11 is a duty of secrecy under the
special regulations on classified information; it is the very condition of the exclusion. So the permission is defeated in every situation the
duty governs (`publish_defeated`), and the two never collide (`not_genuine`). Čl. 20 says the same: it sets aside only an exception 'propisan ovim
zakonom', not a duty of another law. This is the reading on which BIH-1763 is rejected; here it carries more weight, because the exclusion and the
duty have one and the same condition.

**Čl. 20 keeps its cases**: the other exceptions of čl. 19, and documents marked under other laws. The public interest in a classified document
has its way in the ZTP: čl. 9 (no secrecy to hide an offence or an abuse), čl. 22 (the person refused may ask for the secrecy to be lifted), čl. 27.

**The other reading gives no genuine conflict either.** If čl. 2 st. 2 did not reach čl. 20, the two state laws would collide, but ZOSPI is the later law
of the same rank and the ZTP duty is not the narrower norm (it holds whether or not an exception of ZOSPI was established): the framework would
settle the pair for ZOSPI by *lex posterior* (`settled_if_not_excluded`).
-/

namespace BihLaw.Findings.Bih1764

open BihLaw

/-- A document at a state institution, in the hands of its officials and employees with a legal power of access. -/
structure Holding where
  /-- It is classified under the ZTP and the marking has not been removed (ZTP čl. 11 st. 1). -/
  classified : Bool
  /-- The document has been requested and an exception of ZOSPI established (čl. 19, 20 st. 1). -/
  exceptionFound : Bool
  deriving DecidableEq, Repr

inductive Act where
  | publish
  | keepSecret
  deriving DecidableEq, Repr

def zospi (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o slobodi pristupa informacijama na nivou institucija Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 61/23", article }

/-- The public interest of čl. 20 st. 1. -/
def publicInterest : OpenTerm Holding :=
  { term := "ako je to opravdano javnim interesom", source := zospi "čl. 20 st. 1",
    decidedBy := "the institution deciding on the request, under review by the appeals council and the court",
    why := "čl. 20 st. 2 lists circumstances to weigh, not a measure" }

/-- ZOSPI čl. 2 st. 2 (quoted above): a duty of secrecy under the regulations on classified information. -/
def excluded : Exception Holding :=
  { source := zospi "čl. 2 st. 2", holds := fun d => d.classified = true }

/-- ZOSPI čl. 20 st. 1 (quoted above). Conditions encoded: a requested document, an exception established, the public interest. `date`: the day
ZOSPI entered into force (the eighth day after its publication in 2023). -/
def publishAllowed (date : Nat) (es : List (Exception Holding)) : Norm Holding Act :=
  { source := zospi "čl. 20 st. 1"
    enacted := date
    scope := fun d => d.exceptionFound = true ∧ publicInterest.Holds d
    exceptions := es
    deontic := .permission fun _ a => a = .publish }

/-- ZTP čl. 11 st. 1 (quoted above). Condition encoded: the marking stands; the person's power of access is in the situation type. `enacted`: 12/09,
the latest text of the ZTP (published 10. 2. 2009, in force on the eighth day). -/
def secrecy : Norm Holding Act :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti tajnih podataka",
        gazette := "Službeni glasnik BiH 54/05, 12/09", article := "čl. 11 st. 1" }
    enacted := 20090218
    scope := fun d => d.classified = true
    deontic := .duty fun _ a => a = .keepSecret }

/-- Wherever the duty of secrecy holds, čl. 2 st. 2 takes the document out of čl. 20. -/
theorem publish_defeated (date : Nat) {d : Holding} (h : secrecy.applies d) :
    (publishAllowed date [excluded]).Defeated d :=
  ⟨excluded, by simp [publishAllowed], h.1⟩

/-- **BIH-1764 is no genuine conflict**: the two never govern one document. -/
theorem not_genuine (date : Nat) : ¬ GenuineConflict (publishAllowed date [excluded]) secrecy :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inl (publish_defeated date h.1.2.1)) h

/-- Without the exclusion the later law would prevail: the duty of the ZTP also holds where no exception of ZOSPI was established, so it is
not the special norm. -/
theorem settled_if_not_excluded {date : Nat} (hd : 20090218 < date) :
    Settled (publishAllowed date []) secrecy := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by simp [publishAllowed, secrecy, zospi], by decide, hd⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Bool.noConfusion (hp.2.2.1 ⟨true, false⟩ rfl).1
  | posterior => exact Nat.lt_asymm hd hp.2.2.2.2
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨_, h, _⟩ | h
    · exact absurd h (by simp [Rank.Above, publishAllowed, secrecy, zospi])
    · cases h
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih1764
