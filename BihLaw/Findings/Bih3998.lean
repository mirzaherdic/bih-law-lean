import BihLaw.Defeasible

/-!
# BIH-3998: prosecution in Brčko District of an offence under international law committed abroad

* **Code** (Krivični zakon Brčko distrikta) čl. 13 st. 1 to 3: its criminal law applies to a resident who commits an offence abroad, if found in the District or extradited; to a foreigner who commits one
  outside the District against it or its resident, if found there or extradited; and to a foreigner who commits one abroad against a foreign state or a foreigner, 'za koje se po zakonu te države može
  izreći zatvor od pet godina ili teža kazna', when found in the District.
  St. 5: 'U slučajevima iz čl. 13 ovog zakona, gonjenje će se preduzeti samo kad se za krivično djelo kažnjava i po zakonu zemlje u kojoj je djelo učinjeno. Ni u tom slučaju gonjenje se neće preduzeti,
  ako se po zakonu te zemlje gonjenje preduzima po zahtjevu oštećenog, a takav zahtjev nije podnesen.'
  St. 6: 'Tužilac može preduzeti gonjenje iz člana 13 stava 3 ovog zakona, bez obzira na zakon zemlje u kojoj je krivično djelo učinjeno, ako je u pitanju djelo koje je u vrijeme kad je izvršeno smatrano
  krivičnim djelom prema pravilima međunarodnog prava.'
* **Procedure law** (Zakon o krivičnom postupku Brčko distrikta) čl. 210 st. 1: for an offence committed outside BiH the prosecutor may prosecute 'ako je to krivično djelo propisano u zakonu Brčko
  distrikta'. St. 2: the same two conditions as čl. 13 st. 5 of the code. St. 3: 'Tužilac može da preduzme krivično gonjenje bez obzira na zakon države na čijoj je teritoriji krivično djelo učinjeno, u
  slučaju da se radi o krivičnom djelu protiv integriteta Bosne i Hercegovine ili ako se to djelo smatra krivičnim djelom prema pravilima međunarodnog prava.'

**Dates.** Both laws are of 10/03 and entered into force on 1 July 2003 (code, čl. 395 of the consolidated text; procedure law 10/03, čl. 434). Both articles stood in those first texts with the same
rules, so neither is later.

**Readings**, each proved below. No words of the two laws choose between them.
* `conflict`: each article by its own words. The conditions cross: čl. 210 st. 3 also covers a resident not found in the District, čl. 13 st. 5 also acts committed elsewhere in BiH.
* `settled_if_confined`: čl. 210 st. 3 only for persons to whom the code applies. It is then strictly narrower than čl. 13 st. 5 and prevails.
* `settled_for_the_ban`: čl. 13 st. 5 and 6 read together as a rule of their own on offences under international law outside st. 3. The ban is then the narrower rule and prevails.
* `no_collision_if_only_own_condition`: čl. 210 st. 3 lifts only the condition of its own st. 2 and grants nothing against the code.
* `no_collision_if_st6_reaches_all`: čl. 13 st. 6 read beyond its words, for every case of the article.
-/

namespace BihLaw.Findings.Bih3998

open BihLaw

/-- Where the act was committed. -/
inductive Place where
  | district
  /-- Elsewhere in Bosnia and Herzegovina. -/
  | elsewhereInBiH
  | abroad
  deriving DecidableEq

/-- Whom or what the offence was committed against. -/
inductive Victim where
  /-- The District or its resident. -/
  | districtOrResident
  /-- A foreign state or a foreigner. -/
  | foreign
  | other
  deriving DecidableEq

/-- The act and the law of the place. -/
structure Offence where
  place : Place
  victim : Victim
  /-- It is an offence under a law of the District. -/
  inDistrictLaw : Bool
  /-- It is an offence 'protiv integriteta Bosne i Hercegovine'. The witnesses do not use this limb. -/
  againstIntegrity : Bool
  /-- It is punished under the law of the country where it was committed. -/
  punishableThere : Bool
  /-- That law prosecutes it on a request of the injured party. -/
  requestNeeded : Bool
  requestMade : Bool
  /-- Čl. 13 st. 3: the foreign law allows imprisonment of five years or a heavier penalty. -/
  fiveYears : Bool

structure Case where
  offence : Offence
  /-- The offender is a resident of the District; `foreigner`: a foreigner. -/
  resident : Bool
  foreigner : Bool
  foundInDistrict : Bool
  extradited : Bool

/-- What the prosecutor does. -/
inductive Step where
  | prosecute
  | refrain
  deriving DecidableEq

def code (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Krivični zakon Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24", article := article }

def procedure (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o krivičnom postupku Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 33/13 (prečišćeni tekst), 27/14, 3/19, 16/20", article := article }

/-- The words of both laws on offences under international law. -/
def internationalOffence : OpenTerm Offence :=
  { term := "djelo se smatra krivičnim djelom prema pravilima međunarodnog prava"
    source := procedure "čl. 210 st. 3"
    decidedBy := "the prosecutor, then the court"
    why := "neither law lists the offences or names the treaties" }

/-- Code čl. 13 st. 1. -/
def residentAbroad (s : Case) : Prop :=
  s.resident = true ∧ s.offence.place = .abroad ∧ (s.foundInDistrict = true ∨ s.extradited = true)

/-- Code čl. 13 st. 2: 'van teritorije Brčko distrikta', so also elsewhere in BiH. -/
def foreignerAgainstDistrict (s : Case) : Prop :=
  s.foreigner = true ∧ s.offence.place ≠ .district ∧ s.offence.victim = .districtOrResident ∧ (s.foundInDistrict = true ∨ s.extradited = true)

/-- Code čl. 13 st. 3. -/
def foreignerAgainstForeign (s : Case) : Prop :=
  s.foreigner = true ∧ s.offence.place = .abroad ∧ s.offence.victim = .foreign ∧ s.offence.fiveYears = true ∧ s.foundInDistrict = true

/-- The cases of čl. 13 of the code. -/
def casesOf13 (s : Case) : Prop :=
  s.offence.inDistrictLaw = true ∧ (residentAbroad s ∨ foreignerAgainstDistrict s ∨ foreignerAgainstForeign s)

/-- The two conditions shared by code čl. 13 st. 5 and procedure law čl. 210 st. 2. -/
def onlyIfPunishedThere (s : Case) (c : Step) : Prop :=
  c = .prosecute → s.offence.punishableThere = true ∧ (s.offence.requestNeeded = true → s.offence.requestMade = true)

/-- Code čl. 13 st. 5 (quoted above). Exception: st. 6, for the cases of st. 3 only. -/
def ban : Norm Case Step :=
  { source := code "čl. 13 st. 5"
    enacted := 20030701
    scope := casesOf13
    exceptions := [{ source := code "čl. 13 st. 6", holds := fun s => foreignerAgainstForeign s ∧ internationalOffence.Holds s.offence }]
    deontic := .duty onlyIfPunishedThere }

/-- Procedure law čl. 210 st. 3 with st. 1 (quoted above). It names no offender and does not ask where the offender is. -/
def mayProsecute : Norm Case Step :=
  { source := procedure "čl. 210 st. 3"
    enacted := 20030701
    scope := fun s => s.offence.place = .abroad ∧ s.offence.inDistrictLaw = true ∧
      (s.offence.againstIntegrity = true ∨ internationalOffence.Holds s.offence)
    deontic := .permission fun _ c => c = .prosecute }

/-- An act abroad that the law of the place does not punish. -/
def unpunished : Offence :=
  { place := .abroad, victim := .foreign, inDistrictLaw := true, againstIntegrity := false, punishableThere := false, requestNeeded := false, requestMade := false
    fiveYears := false }

/-- An act abroad that the law of the place prosecutes only on a request, which was not made. -/
def noRequest : Offence := { unpunished with punishableThere := true, requestNeeded := true }

/-- A resident of the District found there who committed the act `o`. -/
def byResident (o : Offence) : Case :=
  { offence := o, resident := true, foreigner := false, foundInDistrict := true, extradited := false }

/-- The same resident, neither found in the District nor extradited: čl. 13 does not reach them, čl. 210 st. 3 does. -/
def absent (o : Offence) : Case := { byResident o with foundInDistrict := false }

/-- A foreigner who acted against the District elsewhere in BiH: a case of čl. 13 st. 2, not of čl. 210. -/
def elsewhere : Case :=
  { offence := { unpunished with place := .elsewhereInBiH, victim := .districtOrResident }
    resident := false, foreigner := true, foundInDistrict := true, extradited := false }

theorem elsewhere_in_ban : ban.scope elsewhere :=
  ⟨rfl, .inr (.inl ⟨rfl, by decide, rfl, .inl rfl⟩)⟩

theorem absent_not_in_ban : ¬ ban.scope (absent unpunished) := by
  rintro ⟨_, h | h | h⟩
  · cases h.2.2 <;> contradiction
  · exact Bool.noConfusion h.1
  · exact Bool.noConfusion h.1

/-- Two laws of one day: neither is later, and no clause orders them. Only *specialis* could settle the pair. -/
theorem unsettled {a b : Norm Case Step} (hd : a.enacted = b.enacted) (hab : ¬ MoreSpecific a b) (hba : ¬ MoreSpecific b a)
    (hya : ∀ src, ¬ a.yields src) (hyb : ∀ src, ¬ b.yields src) (hoa : ∀ src, ¬ a.overrides src) (hob : ∀ src, ¬ b.overrides src) :
    ¬ Settled a b ∧ ¬ Settled b a := by
  have key : ∀ {x y : Norm Case Step}, x.enacted = y.enacted → ¬ MoreSpecific x y → (∀ src, ¬ x.overrides src) → (∀ src, ¬ y.yields src) →
      ¬ Settled x y := by
    intro x y hxy hs hox hyy ⟨⟨β, hr, hp⟩, _⟩
    cases β with
    | specialis => exact hs hp.2.2
    | posterior => exact absurd hp.2.2.2.2 (by omega)
    | superior => cases hr
    | express =>
      cases hp with
      | inl h => exact hyy _ h
      | inr h => exact hox _ h.1
  exact ⟨key hd hab hoa hyb, key hd.symm hba hob hya⟩

/-- The two norms collide over a resident found in the District for any act abroad in the District's law that is an offence under international law and that čl. 13 st. 5 bars. -/
theorem collide_resident (o : Offence) (hp : o.place = .abroad) (hd : o.inDistrictLaw = true) (h : internationalOffence.Holds o)
    (hb : ¬ onlyIfPunishedThere (byResident o) .prosecute) : Collide mayProsecute ban (byResident o) := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hp, hd, .inr h⟩, ⟨⟨hd, .inl ⟨rfl, hp, .inl rfl⟩⟩, ?_⟩, .prosecute, rfl, hb⟩
  intro e he
  simp only [ban, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact fun hs => Bool.noConfusion hs.1.1

/-- A resident of the District, found there, committed abroad an offence of the District's law that is also an offence under international law, in a country whose law does not punish it. Čl. 210 st. 3 lets
the prosecutor prosecute regardless of that law. Čl. 13 st. 5 forbids it, and st. 6 lifts the ban only for the foreigner of st. 3. -/
theorem conflict (h : internationalOffence.Holds unpunished) : GenuineConflict mayProsecute ban :=
  ⟨byResident unpunished,
    collide_resident _ rfl rfl h (fun hb => Bool.noConfusion (hb rfl).1),
    unsettled rfl
      (not_moreSpecific_of (t := absent unpunished) ⟨rfl, rfl, .inr h⟩ absent_not_in_ban)
      (not_moreSpecific_of (t := elsewhere) elsewhere_in_ban (fun hs => Place.noConfusion hs.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The same collision where the law of the place punishes the act only on a request that was not made. -/
theorem collide_without_request (h : internationalOffence.Holds noRequest) : Collide mayProsecute ban (byResident noRequest) :=
  collide_resident _ rfl rfl h (fun hb => Bool.noConfusion ((hb rfl).2 rfl))

/-- Control: for the foreigner of st. 3 who committed an offence under international law the two laws agree. -/
theorem agree_on_st3 (s : Case) (h3 : foreignerAgainstForeign s) (h : internationalOffence.Holds s.offence) : ¬ Collide mayProsecute ban s :=
  not_collide_of_defeated_right ⟨_, .head _, h3, h⟩

/-- The permission only for persons to whom the code applies. -/
def mayProsecuteConfined : Norm Case Step :=
  { mayProsecute with scope := fun s => mayProsecute.scope s ∧ casesOf13 s }

/-- Control: it is then strictly narrower than the ban and prevails. -/
theorem settled_if_confined : Settled mayProsecuteConfined ban := by
  refine ⟨⟨.specialis, rfl, rfl, rfl, fun _ h => h.2, elsewhere, elsewhere_in_ban, fun hs => Place.noConfusion hs.1.1⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Place.noConfusion (hp.2.2.1 _ elsewhere_in_ban).1.1
  | posterior => exact absurd hp.2.2.2.2 (Nat.lt_irrefl _)
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (Nat.lt_irrefl _)
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

/-- Čl. 13 st. 5 and 6 as one rule on offences under international law committed abroad outside the cases of st. 3: st. 6 names st. 3, so the others stay under the ban. -/
def banOnInternational : Norm Case Step :=
  { source := code "čl. 13 st. 5, 6"
    enacted := 20030701
    scope := fun s => s.offence.place = .abroad ∧ casesOf13 s ∧ ¬ foreignerAgainstForeign s ∧ internationalOffence.Holds s.offence
    deontic := .duty onlyIfPunishedThere }

/-- Control: compared so, the ban is the narrower rule and prevails. -/
theorem settled_for_the_ban (h : internationalOffence.Holds unpunished) : Settled banOnInternational mayProsecute := by
  have hin : mayProsecute.scope (absent unpunished) := ⟨rfl, rfl, .inr h⟩
  have hout : ¬ banOnInternational.scope (absent unpunished) := fun hs => absent_not_in_ban hs.2.1
  refine ⟨⟨.specialis, rfl, rfl, rfl, fun _ hs => ⟨hs.1, hs.2.1.1, .inr hs.2.2.2⟩, absent unpunished, hin, hout⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hout (hp.2.2.1 _ hin)
  | posterior => exact absurd hp.2.2.2.2 (Nat.lt_irrefl _)
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (Nat.lt_irrefl _)
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

/-- Procedure law čl. 210 st. 2, with st. 3 as no more than its exception. -/
def ownCondition : Norm Case Step :=
  { source := procedure "čl. 210 st. 2"
    enacted := 20030701
    scope := fun s => s.offence.place = .abroad ∧ s.offence.inDistrictLaw = true
    exceptions := [{ source := procedure "čl. 210 st. 3"
                     holds := fun s => s.offence.againstIntegrity = true ∨ internationalOffence.Holds s.offence }]
    deontic := .duty onlyIfPunishedThere }

/-- Control: on that reading the condition of the code stands alone, and a prosecutor who does not prosecute keeps both laws in every case. -/
theorem no_collision_if_only_own_condition (s : Case) : ¬ Collide ownCondition ban s :=
  fun ⟨_, _, hc⟩ => hc .refrain ⟨fun h => Step.noConfusion h, fun h => Step.noConfusion h⟩

/-- The ban with st. 6 read for every case of čl. 13. -/
def banWithWideException : Norm Case Step :=
  { ban with exceptions := [{ source := code "čl. 13 st. 6", holds := fun s => internationalOffence.Holds s.offence }] }

/-- Control: then nothing collides over an offence under international law. -/
theorem no_collision_if_st6_reaches_all (s : Case) (h : internationalOffence.Holds s.offence) : ¬ Collide mayProsecute banWithWideException s :=
  not_collide_of_defeated_right ⟨_, .head _, h⟩

end BihLaw.Findings.Bih3998
