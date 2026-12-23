import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1089 (rejected): members of the Council for Adult Education of Srednjobosanski kanton: appointed by the Government from the minister's final list (Zakon o obrazovanju odraslih osoba čl. 35 st. 1–3) vs the advertised open competition and the first-ranked candidate (FBiH Zakon o ministarskim, vladinim i drugim imenovanjima čl. 3 st. 1, 6 st. 1, 8 st. 1, 12 st. 3)

Formalized in MH-924; decided as its twin BIH-0993 (Zeničko-dobojski kanton) and the police boards (BIH-0691, BIH-0716).

Zakon o obrazovanju odraslih osoba (Službene novine Srednjobosanskog kantona 5/17, 10/21) čl. 35 st. 1: 'Vijeće čine
predsjednik (predstavnik Ministarstva) i deset članova, koje imenuje Vlada Kantona, na prijedlog ministra obrazovanja, na
period od četiri godine, vodeći računa o ravnopravnosti spolova te nacionalnom sastavu Vijeća prema popisu stanovništva iz
1991. godine, zastupljenosti ministarstava obrazovanja i privrede, škola koje se bave obrazovanjem odraslih osoba, udruženja
poslodavaca, Privredne komore Srednjobosanskog kantona, Službe za zapošljavanje Srednjobosanskog kantona i kantonalnog
granskog sindikata privrede.' st. 2: 'Prijedloge kandidata za članove i predsjednika Vijeća podnose rukovodioci organa državne
uprave, jedinice lokalne samouprave, ustanove za obrazovanje odraslih osoba, poslovno-stručne organizacije, sindikati i
udruženja poslodavaca …'. st. 3: 'Konačnu listu kandidata za predsjednika i članove Vijeća utvrđuje ministar obrazovanja.'

Appointments law (Službene novine Federacije BiH 12/03, 34/03, 65/13) čl. 8 st. 1: 'oglas za upražnjenu poziciju se obavezno
mora objaviti'. čl. 12 st. 3: the responsible official will 'osigurati da se izvrši konačno imenovanje kandidata koji je prvi
na rang-listi u skladu s postojećim zakonima, pravilima i propisima'. čl. 3 st. 1, 6 st. 1: no final appointment without the
law's principles and provisions.

**Why the finding is rejected.** Both laws can be honoured in every case (`no_collision`). Čl. 35 says who proposes, who fixes
the list and who appoints. It does not say how the proposers or the minister find their candidates, does not exclude a
competition, and sets no time by which the list must be fixed. The federal law forbids no proposal or list between the
ranking and the appointment, and leaves the appointing body as it is (čl. 18 st. 1). So the seats are advertised by the group
each represents (appointments law čl. 7 st. 2), the applicants are ranked, the bodies of st. 2 propose the first-ranked, the
minister lists them and the Government appoints them. That somebody else might be proposed or listed is a question of
compliance. The collision appears only when the list is a fact nobody can change (`collide_if_list_fixed`).

Not used, and left open as in BIH-0399, BIH-0716 and BIH-0993: whether čl. 35 st. 2–3 is a 'posebni postupak izbora' to which
the federal law gives way (its čl. 9 st. 3), and whether an advisory body of the Ministry (čl. 36) is a 'regulirani organ' (its
čl. 2 st. 1 tač. 1.5). Either would only remove the collision in another way.

Modelling choices. The ten members only: the president is by law a representative of the Ministry. Situation: a new Council,
with the ten applicants ranked first for the ten seats (persons are numbers) and the group each represents. Each group has a
first-ranked applicant because the seats are advertised by group (`represented`). 'vodeći računa o … zastupljenosti' is encoded
strictly, as a duty that every group be represented. The balance of sexes and peoples has no measure in the article: it is a
matter to be weighed (`balanceWeighed`), which the criteria can do; the federal law asks for the same care (čl. 3 st. 2 tač. D).
-/

namespace BihLaw.Findings.Bih1089

/-- The groups čl. 35 st. 1 names. -/
inductive Group where
  | educationMinistry | economyMinistry | schools | employers | chamber | employmentService | union

/-- The ranked result for the ten members of a new Council. -/
structure Council where
  /-- The applicant ranked first for each seat. -/
  first : List Nat
  seats : first.length = 10
  distinct : first.Nodup
  group : Nat → Group
  represented : ∀ g, ∃ p ∈ first, group p = g

/-- How the members are appointed. -/
structure Appointment where
  /-- The seats were advertised and the applicants reviewed and ranked (appointments law čl. 8–12). -/
  competition : Bool
  /-- The balance of sexes and the national composition were taken into account (čl. 35 st. 1). -/
  balanceWeighed : Bool
  /-- The candidates the bodies of čl. 35 st. 2 proposed. -/
  proposed : List Nat
  /-- The minister's final list (čl. 35 st. 3). -/
  finalList : List Nat
  appointed : List Nat

def aduSource : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o obrazovanju odraslih osoba",
    gazette := "Službene novine Srednjobosanskog kantona 5/17, 10/21", article := "čl. 35 st. 1" }

def appointmentsSource : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o ministarskim, vladinim i drugim imenovanjima Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 12/03, 34/03, 65/13", article := "čl. 12 st. 3" }

/-- What čl. 35 st. 1–3 require: ten different persons, from the minister's list, which is drawn from the proposals, with
every group represented and the balance weighed. -/
def FromList (s : Council) (c : Appointment) : Prop :=
  c.appointed.length = 10 ∧ c.appointed.Nodup ∧ (∀ p ∈ c.finalList, p ∈ c.proposed) ∧
  (∀ p ∈ c.appointed, p ∈ c.finalList) ∧ (∀ g, ∃ p ∈ c.appointed, s.group p = g) ∧ c.balanceWeighed = true

/-- Čl. 35 st. 1–3 (quoted above), for every Council the Government appoints. -/
def ministersList : Norm Council Appointment :=
  { source := aduSource
    scope := fun _ => True
    deontic := .duty FromList }

/-- Appointments law čl. 8 st. 1 and 12 st. 3, with čl. 3 st. 1 and 6 st. 1 (quoted above). The grounds for passing over the
first-ranked are left out, which only makes this norm stricter. -/
def openCompetition : Norm Council Appointment :=
  { source := appointmentsSource
    scope := fun _ => True
    deontic := .duty fun s c => c.competition = true ∧ c.appointed = s.first }

/-- Whoever is ranked first, one appointment honours both laws: the first-ranked are proposed, listed and appointed. -/
theorem no_collision (s : Council) : ¬ Collide ministersList openCompetition s :=
  fun ⟨_, _, h⟩ => h ⟨true, true, s.first, s.first, s.first⟩
    ⟨⟨s.seats, s.distinct, fun _ hp => hp, fun _ hp => hp, s.represented, rfl⟩, rfl, rfl⟩

/-- The rejection of BIH-1089. -/
theorem not_genuine : ∀ s, ¬ GenuineConflictAt ministersList openCompetition s :=
  fun s h => no_collision s h.1

/-- A ranked result exists: ten applicants, one for each of six groups and four for the union. -/
def someCouncil : Council :=
  { first := List.range 10
    seats := by decide
    distinct := by decide
    group := fun p => match p with
      | 0 => .educationMinistry | 1 => .economyMinistry | 2 => .schools | 3 => .employers | 4 => .chamber
      | 5 => .employmentService | _ => .union
    represented := by
      intro g
      cases g
      · exact ⟨0, by decide, rfl⟩
      · exact ⟨1, by decide, rfl⟩
      · exact ⟨2, by decide, rfl⟩
      · exact ⟨3, by decide, rfl⟩
      · exact ⟨4, by decide, rfl⟩
      · exact ⟨5, by decide, rfl⟩
      · exact ⟨6, by decide, rfl⟩ }

/-- Both norms govern every Council (the theorem above is not vacuous). -/
theorem both_apply (s : Council) : ministersList.applies s ∧ openCompetition.applies s :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial⟩

/-- The candidate's reading, not taken: the minister's list is a fact that cannot change. -/
def fixedList (fixed : List Nat) : Norm Council Appointment :=
  { ministersList with deontic := .duty fun s c => FromList s c ∧ c.finalList = fixed }

/-- With the list fixed without one of the first-ranked, no appointment honours both. -/
theorem collide_if_list_fixed (s : Council) (fixed : List Nat) (p : Nat) (hp : p ∈ s.first) (h : p ∉ fixed) :
    Collide (fixedList fixed) openCompetition s := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro c ⟨⟨hl, hf⟩, _, ha⟩
  apply h
  rw [← hf]
  exact hl.2.2.2.1 p (by rw [ha]; exact hp)

end BihLaw.Findings.Bih1089
