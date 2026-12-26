import BihLaw.Defeasible

/-!
# BIH-2344, cross-check (MH-2167)

Second formalization, written from the claim and the articles in `corpus/` only.

A municipality puts a device at the door of the server room of its registers to authenticate its employees. The rulebook lets it choose
'čitanje kartica, PIN kod ili biometrijski podatak' (čl. 9 tač. 1). The state law allows employees' biometric data for entry only if a law
prescribes it, or as an alternative to another solution and with the employee's explicit consent (čl. 57b).

`no_conflict_with_consent_and_alternative_only`: were the rulebook read to allow the biometric reader only beside another
solution and with consent, nothing would collide.
-/

namespace BihLaw.Findings.Bih2344CrossCheck

inductive Device where
  | card
  | pin
  | biometric
  deriving DecidableEq

structure Situation where
  /-- Rooms with the computer systems that process data of the registers. -/
  serverRoom : Bool
  /-- The person is an authorised employee of the municipality ('namještenik' or 'državni službenik'). -/
  authorisedEmployee : Bool
  /-- The municipality has the means ('prema mogućnostima'). -/
  feasible : Bool
  explicitConsent : Bool
  /-- A law (not a rulebook) prescribes biometric data for this entry. -/
  prescribedByLaw : Bool
  /-- A card or a code would protect the room as well. -/
  otherMeansSuffice : Bool
  begunBefore : Bool
  date : Nat

structure Conduct where
  /-- The device the employee must use at the door. -/
  device : Device
  /-- Another way to enter is open to the employee. -/
  alternativeOffered : Bool

/-- Rulebook čl. 9 tač. 1: access is 'isključivo dozvoljen ovlaštenim službenim licima', 'te je potrebno osigurati sljedeće uvjete: 1) da se prema
mogućnostima na ulaznim vratima ugradi uređaj za autentifikaciju namještenika i državnih službenika (čitanje kartica, PIN kod ili
biometrijski podatak)'. 'Ili' leaves the choice of any one of the three; nothing asks for a second way in or for consent. `restricted`:
the control reading, that the biometric reader is allowed only within čl. 57b. -/
def anyReader (restricted : Prop) : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .fbih
        rank := .bylaw
        act := "Pravilnik o tehničkoj zaštiti objekata i prostora za smještaj i čuvanje matičnih knjiga, spisa i matičnog registra"
        gazette := "Službene novine Federacije BiH 68/12, 59/13"
        article := "čl. 9 tač. 1" }
    scope := fun s => s.serverRoom = true ∧ s.authorisedEmployee = true ∧ s.feasible = true
    deontic := .permission fun s c =>
      restricted → c.device = .biometric → c.alternativeOffered = true ∧ s.explicitConsent = true }

def protectionLaw (article : String) : Source :=
  { jurisdiction := .state
    rank := .law
    act := "Zakon o zaštiti ličnih podataka"
    gazette := "Službeni glasnik BiH 12/25"
    article := article }

/-- State čl. 11 st. 1 forbids biometric data 'u svrhu jedinstvene identifikacije lica'. Čl. 57b: 'Dopuštena je obrada biometrijskih podataka zaposlenika
u svrhu evidentiranja radnog vremena i radi ulaska i izlaska iz službenih prostorija, ako je propisano zakonom ili ako se takva obrada provodi
kao alternativa drugom rješenju …, uz uslov da je zaposlenik dao izričitu saglasnost'. The condition of consent is read with the second case
only, the reading kinder to the rulebook.

Exceptions: a law (the law on registers, čl. 58 and čl. 79 st. 1 tač. 4, only empowers the minister to regulate protection); the
necessity of čl. 57a st. 1 to protect property or classified data, granted wherever a card or a code would not do, though čl. 57b
is the special rule for employees; čl. 116 st. 2. -/
def employeeBiometrics : Norm Situation Conduct :=
  { source := protectionLaw "čl. 57b, čl. 11 st. 1"
    scope := fun s => s.authorisedEmployee = true ∧ 20251005 ≤ s.date
    exceptions :=
      [ { source := protectionLaw "čl. 57b (propisano zakonom)", holds := fun s => s.prescribedByLaw = true },
        { source := protectionLaw "čl. 57a st. 1", holds := fun s => s.otherMeansSuffice = false },
        { source := protectionLaw "čl. 116 st. 2", holds := fun s => s.begunBefore = true ∧ s.date ≤ 20270308 } ]
    deontic := .duty fun s c =>
      c.device = .biometric → c.alternativeOffered = true ∧ s.explicitConsent = true }

/-- A reader installed in 2026; the employee has not consented; a card would do. -/
def witness : Situation :=
  { serverRoom := true, authorisedEmployee := true, feasible := true, explicitConsent := false, prescribedByLaw := false,
    otherMeansSuffice := true, begunBefore := false, date := 20261201 }

/-- In 2026 the municipality installs a fingerprint reader as the only way into its server room; a registrar has not consented.
The rulebook names that device as one of three equal choices. The state law forbids it: no law prescribes it, there is no
alternative and no consent. Two legal orders, neither yields. -/
theorem conflict : GenuineConflict (anyReader False) employeeBiometrics := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl, rfl⟩, ?_⟩, ⟨⟨rfl, by decide⟩, ?_⟩, ⟨.biometric, false⟩, fun h => h.elim, ?_⟩, ?_⟩
  · intro e he; cases he
  · intro e he
    simp only [employeeBiometrics, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl | rfl <;> simp [witness]
  · intro h; exact absurd (h rfl).1 (by decide)
  · exact unsettled_of_order_ne (by simp [anyReader, employeeBiometrics, protectionLaw]) (fun h => h) (fun h => h)

/-- Control: the collision rests on the free choice the rulebook gives. -/
theorem no_conflict_with_consent_and_alternative_only : ¬ GenuineConflict (anyReader True) employeeBiometrics := by
  rintro ⟨s, hg⟩
  obtain ⟨c, hp, hn⟩ := hg.1.2.2
  exact hn (hp trivial)

end BihLaw.Findings.Bih2344CrossCheck
