import BihLaw.Defeasible

/-!
# BIH-2117 (rejected): staff data of the Indirect Taxation Authority: to be published (state Zakon o slobodi pristupa informacijama čl. 14 st. 1, st. 2 tač. b) against the confidential staff records (state Zakon o Upravi za indirektno oporezivanje čl. 49 st. 3)

Formalized in MH-1557.

Zakon o slobodi pristupa informacijama na nivou institucija Bosne i Hercegovine (ZOSPI; Službeni glasnik BiH 61/23).
* Čl. 14 st. 1: 'Institucija BiH dužna je na svojoj internetskoj stranici ili na drugi pogodan način redovno objavljivati i ažurirati informacije iz svog djelokruga rada …'
* Čl. 14 st. 2 tač. b: this includes 'informacije o zaposlenima (ime i prezime, radno mjesto, stepen školske spreme, iznos plaće i kontakt-informacije)'.
* Čl. 19 st. 3: the restriction for privacy 'se ne primjenjuje na informacije o imenima zaposlenih … njihovim plaćama … kao i njihove kvalifikacije'.

Zakon o Upravi za indirektno oporezivanje (Službeni glasnik BiH 89/05).
* Čl. 49 st. 1: the Authority 'vodi evidenciju relevantnih profesionalnih i ličnih podataka svih zaposlenih'.
* Čl. 49 st. 3: 'Podaci iz evidencije su povjerljivi i mogu se koristiti za potrebe UIO i dostavljati nadležnim organima u skladu sa zakonom.' Publication is neither use nor delivery to a competent body.

**If the two collide, the later law prevails.** Both are state laws, and neither names the other. ZOSPI is of 2023, the law on the Authority of 2005 and never amended. *Lex specialis* does not point back: the
confidentiality covers one institution, but also data čl. 14 does not list, such as disciplinary measures (čl. 49 st. 4). The conditions cross, so *lex posterior* alone orders the two (`settled`, `not_genuine`).
The result fits the text of the later law, which names exactly these items and lifts the privacy restriction from names, pay and qualifications.

**If čl. 49 protects only the records, they do not collide.** The Authority can then publish the same items from another source, such as its payroll or staffing plan (`no_collision_if_only_the_record`).

**What the rejection rests on.** A genuine conflict needs another reading: that the confidentiality is special for the Authority, compared only among the items čl. 14 lists (`conflict_if_compared_by_items`). It is
not taken, because čl. 49 st. 3 does not single those items out. The register of employees of čl. 62a of the civil service law (18/24) is a later rule with its own answer: BIH-2118. The law on the protection of
personal data (12/25) čl. 53 lets a public body disclose personal data 'u skladu sa zakonom koji se primjenjuje na taj organ'; it does not order the two laws.
-/

namespace BihLaw.Findings.Bih2117

open BihLaw

/-- An item of data on an employee of a state institution. -/
structure StaffDatum where
  /-- name, post, level of education, pay or contact information (ZOSPI čl. 14 st. 2 tač. b) -/
  listed : Bool
  /-- professional or personal data in the Indirect Taxation Authority's staff records (ZUIO čl. 49 st. 1) -/
  inRecords : Bool
  /-- an exception of ZOSPI restricts access to it (čl. 19) -/
  restricted : Bool
  deriving DecidableEq, Repr

/-- Conduct: whether the institution publishes the item, and whether it takes it from the staff records. -/
structure Handling where
  published : Bool
  fromRecord : Bool
  deriving DecidableEq, Repr

def zospi (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o slobodi pristupa informacijama na nivou institucija Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 61/23", article }

def other (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Upravi za indirektno oporezivanje",
    gazette := "Službeni glasnik BiH 89/05", article }

/-- ZOSPI čl. 14 st. 1, st. 2 tač. b (quoted above). Condition: one of the items listed. Exception: a restriction of čl. 19. `date`: the day ZOSPI entered into force (the eighth day after its publication in 2023). -/
def publish (date : Nat) : Norm StaffDatum Handling :=
  { source := zospi "čl. 14 st. 1, st. 2 tač. b"
    enacted := date
    scope := fun d => d.listed = true
    exceptions := [{ source := zospi "čl. 19", holds := fun d => d.restricted = true }]
    deontic := .duty fun _ c => c.published = true }

/-- ZUIO čl. 49 st. 3 (quoted above). Condition: data of the staff records. `since`: the day 89/05 entered into force (published 23. 12. 2005; its exact day was not read). -/
def confidential (since : Nat) : Norm StaffDatum Handling :=
  { source := other "čl. 49 st. 3"
    enacted := since
    scope := fun d => d.inRecords = true
    deontic := .duty fun _ c => c.published = false }

/-- The pay of an employee of the Authority, held in the staff records; no exception restricts it. -/
def witness : StaffDatum := ⟨true, true, false⟩

/-- As worded, the two collide there. -/
theorem collide (date since : Nat) : Collide (publish date) (confidential since) witness := by
  refine ⟨⟨rfl, ?_⟩, Norm.applies_of_no_exceptions rfl rfl, fun c h => ?_⟩
  · intro e he
    rw [List.mem_singleton.1 he]
    exact fun h => Bool.noConfusion h
  · exact Bool.noConfusion (h.1.symm.trans h.2)

/-- **The rejection**: the later law prevails, and the confidentiality is not the narrower rule, since it also covers data čl. 14 does not list. -/
theorem settled {date since : Nat} (hold : 0 < since) (hd : since < date) : Settled (publish date) (confidential since) := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by simp [publish, confidential, zospi, other], hold, hd⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Bool.noConfusion (hp.2.2.1 { witness with listed := false } rfl)
  | posterior => exact Nat.lt_asymm hd hp.2.2.2.2
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨_, h, _⟩ | h
    · exact absurd h (by simp [Rank.Above, publish, confidential, zospi, other])
    · cases h
    · exact h
  | express => exact hp.elim id And.left

theorem not_genuine {date since : Nat} (hold : 0 < since) (hd : since < date) : ¬ GenuineConflict (publish date) (confidential since) :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl (settled hold hd)) h

/-! ## The other readings -/

/-- Čl. 49 st. 3 read as protecting the records only: the item may not be published from them. -/
def recordOnly (since : Nat) : Norm StaffDatum Handling :=
  { confidential since with deontic := .duty fun _ c => ¬ (c.published = true ∧ c.fromRecord = true) }

/-- Publishing the item from another source honours both. -/
theorem no_collision_if_only_the_record (date since : Nat) (d : StaffDatum) : ¬ Collide (publish date) (recordOnly since) d :=
  fun h => h.2.2 ⟨true, false⟩ ⟨rfl, fun h' => Bool.noConfusion h'.2⟩

/-- The confidentiality compared only among the items čl. 14 lists (**not** the reading taken). -/
def confidentialByItems (since : Nat) : Norm StaffDatum Handling :=
  { confidential since with scope := fun d => d.inRecords = true ∧ d.listed = true }

theorem conflict_if_compared_by_items {date since : Nat} (hold : 0 < since) (hd : since < date) :
    GenuineConflict (publish date) (confidentialByItems since) := by
  have hc := collide date since
  refine ⟨witness, ⟨hc.1, ⟨⟨rfl, rfl⟩, hc.2.1.2⟩, hc.2.2⟩, ?_⟩
  exact (unsettled_specialis_posterior (a := confidentialByItems since) (b := publish date)
    ⟨rfl, rfl, fun _ h => h.2, { witness with inRecords := false }, rfl, fun h => Bool.noConfusion h.1⟩
    ⟨rfl, rfl, by simp [publish, confidentialByItems, confidential, zospi, other], hold, hd⟩).symm

end BihLaw.Findings.Bih2117
