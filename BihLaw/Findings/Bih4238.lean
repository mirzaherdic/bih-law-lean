import BihLaw.Findings.Bih4237

/-!
# BIH-4238: 30 to 90 days apart in special rooms by decision of the treatment sector (house rules of the prison in Zenica čl. 173) vs serving apart only for health or where a law provides it (FBiH law on the execution of criminal sanctions čl. 15 st. 2, 99 st. 1, 6)

Formalized in MH-3684. The law's norm, its readings and the shared lemma are in `BihLaw/Findings/Bih4237.lean`, with the quotes of the law.

House rules of 7. 12. 2017, čl. 173:
* st. 1: 'Osuđene osobe koje kontinuirano narušavaju bezbjednost Zavoda i ugrožavaju sigurnost drugih osuđenih osoba i imovine mogu se izdvojiti iz
  kolektiva u posebne prostorije radi pojačanog individualnog tretmana.'
* st. 2: 'Sektor za poslove odgoja-tretmana uz konsultacije sa Sektorom za poslove osiguranja donosi odluku o određivanju i prekidu mjere pojačanog
  individualnog tretmana'
* st. 3: 'Izdvajanja iz kolektiva ne može biti kraće od 30 niti duže od 90 dana.'

Čl. 129 to 134 of the same house rules carry out the isolation of law čl. 99, with the director's ruling and the Ministry's consent. So čl. 173 is another measure,
not a short description of that one.

**Readings.**
* 'Odvojeno od ostalih' (law čl. 15 st. 2). Taken: away from the rest of the prisoners. If it means alone, the house rules still collide, since 'u posebne
  prostorije' does not ask for a group (`conflict_if_apart_means_alone`). Nothing collides if it means alone **and** the measure is only life in a smaller group
  (`no_collision_if_only_a_group`). For that speaks čl. 174 st. 1 (classes and sport may be allowed) and the department of čl. 173 st. 4.
* 'Predviđeno zakonom'. Law čl. 13 (treatment fitted to the person, classification) and čl. 125 st. 1 (the treatment unit 'preduzima potrebne mjere') name no
  separation. If they, or house rules under čl. 100, provided it, nothing would collide (`no_collision_if_treatment_provides`).

Modelling choices.
* The consultation of st. 2 is taken as done. It gives the decision to nobody else.
* The day the house rules entered into force is not in the text (čl. 211: the day of the Minister's consent), so `enacted` is left out. It changes nothing between a bylaw and a law.
-/

namespace BihLaw.Findings.Bih4238

open BihLaw BihLaw.Findings.Bih4237

def houseRules (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o kućnom redu Kazneno-popravnog zavoda zatvorenog tipa Zenica"
    gazette := "not in the gazette: website of the prison in Zenica, broj 01-02-5103/17 of 7. 12. 2017", article }

/-- What čl. 173 st. 1 to 3 allows: 30 to 90 days apart, decided by the treatment sector. `groupOnly`: the measure is life in a smaller group. -/
def Allowed (groupOnly : Bool) (_ : Situation) (c : Conduct) : Prop :=
  c.apart = true ∧ c.decidedBy = .treatmentSector ∧ 30 * 24 ≤ c.hours ∧ c.hours ≤ 90 * 24 ∧ (groupOnly = true → c.alone = false)

/-- House rules čl. 173 (quoted above). Conditions: this prison, and a prisoner who keeps disturbing its security and endangering others and property. -/
def intensifiedTreatment (groupOnly : Bool) : Norm Situation Conduct :=
  { source := houseRules "čl. 173 st. 1, 2 i 3"
    scope := fun s => s.prison = .zenica ∧ s.keepsEndangering = true
    deontic := .permission (Allowed groupOnly) }

/-- A healthy prisoner who keeps attacking others. -/
def attacker : Situation :=
  { prison := .zenica, healthRequires := false, seriousBreach := true, officerSeesDanger := true, outsideWorkingHours := false
    procedureOpened := true, keepsEndangering := true }

/-- Sixty days alone in a room of pavilion IV by decision of the treatment sector; the director has not ruled and the Ministry has not consented. -/
def sixtyDays : Conduct := { apart := true, alone := true, decidedBy := .treatmentSector, ministryConsents := false, hours := 60 * 24 }

theorem allowed_sixtyDays : Allowed false attacker sixtyDays := by simp [Allowed, sixtyDays]

/-- The treatment sector puts a prisoner who keeps attacking others apart for sixty days. The house rules allow it. The law lets a prisoner serve apart only for
health or where a law provides it, and against such a danger it provides isolation, which the director orders with the Ministry's consent. A bylaw against its law:
no rule reconciles them. -/
theorem conflict : GenuineConflict (intensifiedTreatment false) (apartOnlyByLaw plain) :=
  genuine_against_law attacker sixtyDays (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩) rfl allowed_sixtyDays
    (by simp [plain, attacker, sixtyDays, ProvidedByLaw]) rfl (fun _ h => h)

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails (apartOnlyByLaw plain) (intensifiedTreatment false) attacker :=
  (superior_beats_posterior (a := apartOnlyByLaw plain) (b := intensifiedTreatment false) (s := attacker) rfl (by decide) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl trivial) (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩)).2

/-! ## Controls -/

/-- 'Odvojeno od ostalih' read as alone. -/
def aloneReading : Reading := { plain with servesApart := fun _ c => c.apart = true ∧ c.alone = true }

/-- Also then the house rules collide: they do not rule out a room for one. -/
theorem conflict_if_apart_means_alone : GenuineConflict (intensifiedTreatment false) (apartOnlyByLaw aloneReading) :=
  genuine_against_law attacker sixtyDays (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩) rfl allowed_sixtyDays
    (by simp [aloneReading, plain, attacker, sixtyDays, ProvidedByLaw]) rfl (fun _ h => h)

/-- If 'odvojeno' means alone and the measure is only life in a smaller group, nothing collides. -/
theorem no_collision_if_only_a_group (s : Situation) : ¬ Collide (intensifiedTreatment true) (apartOnlyByLaw aloneReading) s :=
  no_collision_of_lawful s rfl fun _ _ hc hs => Bool.noConfusion ((hc.2.2.2.2 rfl).symm.trans hs.2)

/-- If the law's provisions on treatment, or house rules made under it, counted as providing the separation, nothing would collide. -/
theorem no_collision_if_treatment_provides (r : Reading) (g : Bool) (h : ∀ s c, Allowed g s c → r.byRule s c) (s : Situation) :
    ¬ Collide (intensifiedTreatment g) (apartOnlyByLaw r) s :=
  no_collision_of_lawful s rfl fun c _ hc _ => Or.inr (Or.inr (h s c hc))

end BihLaw.Findings.Bih4238
