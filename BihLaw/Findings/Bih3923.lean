import BihLaw.Defeasible

/-!
# BIH-3923: a request to delete a later company's confusable name from the Brčko register: three months and three years (Zakon o preduzećima čl. 17 st. 3) vs 15 and 90 days (Zakon o registraciji poslovnih subjekata čl. 71 st. 3)

Službeni glasnik Brčko distrikta BiH 49/11, 11/20 (company law); 11/20 (registration law). Formalized in MH-2603.

* company law čl. 17 st. 3: 'Ako registrovano preduzeće smatra da se naziv drugog preduzeća ne razlikuje jasno od njegovog naziva, može podnijeti zahtjev za brisanje naziva kasnijeg registrovanog preduzeća iz Registra, kao i tužbu radi naknade štete … u roku od tri (3) mjeseca od saznanja spornog
  naziva, a najkasnije u roku od tri (3) godine od objavljivanja spornog naziva u Službenom glasniku.' Only the request for deletion is formalized.
* registration law čl. 71 st. 2: 'Osoba koja ima pravni interes može nadležnom registarskom sudu podnijeti zahtjev za brisanje neosnovanog konačnog upisa.' St. 3: 'Zahtjev iz stava 2 ovog člana može se podnijeti u roku od 15 dana od dana saznanja za upis, a najkasnije u roku od 90 dana od dana
  objavljivanja na oglasnoj tabli suda i internetskoj stranici Registra.'
* registration law čl. 2 item o: 'Brisanje iz Registra' is every entry that means the end of the subject 'odnosno prestanak važenja pojedinačnog podatka upisanog u Glavnoj knjizi Registra'. So the deletion of a name alone is a deletion too.
* registration law čl. 72 item c: an entry is unfounded where 'po zakonu, upis bio nedopustiv'. Company law čl. 17 st. 1 and 2: a name must differ clearly from those registered, and the court refuses an entry where it does not; also registration law čl. 51 st. 1 for the same or a similar trade. So the entry
  čl. 17 st. 3 attacks is one of the unfounded entries, and the older company has a legal interest: every case of čl. 17 st. 3 is a case of čl. 71 (an inference).

**Priority.** The registration law is later and general; čl. 17 st. 3 is earlier and special. The rules point opposite ways (`unsettled_specialis_posterior`), and no clause decides: registration law čl. 89 repeals only the older registration law. 11/20 also amended the company law and left čl. 17 alone.
Dates: čl. 17 is dated by 29 November 2011, the day the consolidated text was established, the latest day possible (it goes back to 11/01); the registration law by 1 January 2021, when its application began (čl. 90).

**Readings not taken.**
* 'Smatra' in čl. 17 st. 3 covers also the company that is wrong about the names, and čl. 71 only entries that are in fact unfounded: then the conditions cross and the later law prevails (`settled_if_mistaken_covered`). Not taken: both articles set the time for a request, whose merits the court decides later
  (registration law čl. 73 st. 3), so both are compared by what the request claims.
* Company law čl. 18 st. 1 ('upisuje se u Registar po postupku propisanim Zakonom o registraciji …') hands the time for a deletion to the registration law (`no_conflict_if_referred`). Not taken: it speaks of entering a company, and for the request it would empty čl. 17 st. 3.
-/

namespace BihLaw.Findings.Bih3923

open BihLaw

/-- What a request for deletion attacks. -/
inductive Claim where
  /-- the name of a later registered company does not differ clearly from the applicant's own -/
  | confusableName
  /-- another entry that was not permitted -/
  | otherEntry
  deriving DecidableEq

/-- A person with a legal interest who asks the registration court to delete a final entry. -/
structure Request where
  /-- the applicant is a registered company, entered before the one attacked -/
  olderCompany : Bool
  claim : Claim
  /-- the claim is right -/
  wellFounded : Bool

/-- When the request is filed, in full days since each event. -/
structure Filing where
  sinceLearned : Nat
  /-- since publication in the Official Gazette (company law) -/
  sinceGazette : Nat
  /-- since publication on the court's notice board and the Register's website (registration law) -/
  sinceNoticeBoard : Nat

def companyLaw (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o preduzećima Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 49/11, 11/20", article }

def registrationLaw (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o registraciji poslovnih subjekata u Brčko distriktu Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 11/20", article }

/-- Company law čl. 17 st. 3. Conditions: a registered company; it claims that the name of a later one does not differ clearly from its own. Allowed: to file within three months of learning of the name and three years of its publication. Three months are never under 89 days and three years never under
1,095, so the permission is written here no wider than the article. -/
def threeMonths : Norm Request Filing :=
  { source := companyLaw "čl. 17 st. 3", enacted := 20111129,
    scope := fun s => s.olderCompany = true ∧ s.claim = .confusableName,
    deontic := .permission fun _ c => c.sinceLearned ≤ 89 ∧ c.sinceGazette ≤ 1095 }

/-- Registration law čl. 71 st. 2 and 3. Condition: a request of a person with a legal interest to delete a final entry as unfounded (the situation type). Lawful: filed within 15 days of learning of the entry and 90 days of its publication. -/
def fifteenDays : Norm Request Filing :=
  { source := registrationLaw "čl. 71 st. 2, 3", enacted := 20210101,
    scope := fun _ => True,
    deontic := .duty fun _ c => c.sinceLearned ≤ 15 ∧ c.sinceNoticeBoard ≤ 90 }

theorem narrower : MoreSpecific threeMonths fifteenDays :=
  ⟨fun _ _ => trivial, ⟨false, .otherEntry, true⟩, trivial, fun h => Bool.noConfusion h.1⟩

theorem special_against_later : ¬ Settled threeMonths fifteenDays ∧ ¬ Settled fifteenDays threeMonths :=
  unsettled_specialis_posterior ⟨rfl, rfl, narrower⟩ ⟨rfl, rfl, by decide, by decide, by decide⟩

theorem collision (w : Bool) : Collide threeMonths fifteenDays ⟨true, .confusableName, w⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
    ⟨60, 365, 365⟩, ⟨by decide, by decide⟩, fun h => absurd h.1 (by decide)⟩

/-- The witness in words: a company learns that a later one was registered under a name easily taken for its own, and asks for its deletion 60 days after learning of it and a year after publication. By čl. 17 st. 3 it is in time; by čl. 71 st. 3 it is late on both counts. -/
theorem conflict : GenuineConflict threeMonths fifteenDays :=
  ⟨⟨true, .confusableName, true⟩, collision true, special_against_later⟩

/-! ## Controls -/

/-- A request within 15 days of learning and 90 days of either publication is in time under both laws. -/
theorem early_request_in_time (c : Filing) (h : c.sinceLearned ≤ 15) (hg : c.sinceGazette ≤ 90) (hn : c.sinceNoticeBoard ≤ 90) :
    (c.sinceLearned ≤ 89 ∧ c.sinceGazette ≤ 1095) ∧ (c.sinceLearned ≤ 15 ∧ c.sinceNoticeBoard ≤ 90) := by
  omega

/-- The reading not taken: čl. 71 governs only requests against entries that are in fact unfounded. -/
def fifteenDaysFounded : Norm Request Filing := { fifteenDays with scope := fun s => s.wellFounded = true }

/-- Then čl. 17 st. 3, which also covers the mistaken company, is not narrower, and the later law prevails. -/
theorem settled_if_mistaken_covered : Settled fifteenDaysFounded threeMonths := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, fun β h => ?_⟩
  cases β with
  | specialis => exact Bool.noConfusion (h.2.2.1 ⟨true, .confusableName, false⟩ ⟨rfl, rfl⟩)
  | posterior => exact absurd h.2.2.2.2 (by decide)
  | superior =>
    rcases h.1 with ⟨_, h⟩ | ⟨h, _, _⟩ | h
    · exact absurd h (by decide)
    · cases h
    · exact h
  | express => exact h.elim id (fun h => h.1)

/-- The reading not taken: company law čl. 18 st. 1 leaves the request for deletion to the registration law. -/
def threeMonthsReferred : Norm Request Filing :=
  { threeMonths with exceptions := [{ source := companyLaw "čl. 18 st. 1", holds := fun _ => True }] }

theorem no_conflict_if_referred : ¬ GenuineConflict threeMonthsReferred fifteenDays :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inl ⟨_, List.Mem.head _, trivial⟩) h

end BihLaw.Findings.Bih3923
