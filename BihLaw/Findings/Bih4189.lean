import BihLaw.Defeasible

/-!
# BIH-4189: data on persons convicted of sexual offences against children are kept for ever (RS law on the register čl. 7 st. 3) vs interference with private life only where necessary (European Convention čl. 8)

Formalized in MH-3673. The result rests on one open term.

**The register law** ("R", Službeni glasnik Republike Srpske 28/23):
* čl. 3 to 5: who is entered: persons finally convicted of the listed offences. Čl. 6 st. 1: what is entered, with address (tač. 5), employment (tač. 11), photographs (tač. 12) and 'DNK profil osuđenog' (tač. 13).
* čl. 7 st. 1: the register is kept by a unit of the Ministry of the Interior. St. 3: 'Podaci iz Registra vode se trajno i ne brišu se.' No article makes an exception, sets a review or lets the person or a court ask for deletion. St. 2 refers to the
  rules on the criminal record for how the register is kept; the rulebook was not found, but a rule on keeping it cannot bring in a deletion that st. 3 excludes.
* čl. 16 st. 3: the duties to report and to stay away end twenty years after the sentence, if no such offence follows. The data stay.

**The Convention** (Bosnian translation of the Council of Europe), čl. 8 st. 1: 'Svako ima pravo na poštivanje svog privatnog i porodičnog života, doma i prepiske.' St. 2: 'Javna vlast se ne miješa u vršenje ovog prava, osim ako je takvo
miješanje predviđeno zakonom i ako je to neophodna mjera u demokratskom društvu u interesu …' (listed aims). The register law is the law st. 2 asks for, so only necessity is left. That storing such data interferes with private life is the
Court's settled view (S. and Marper v. the United Kingdom, as cited in Gaughran).

**The Constitution of BiH**, čl. II st. 2: the rights of the Convention apply directly and 'imaju prioritet nad svim ostalim zakonima'; st. 6 binds every authority within the entities. So čl. 8 speaks to the unit that keeps the register.

**The open term.** Whether keeping the data is still necessary is for the courts. Judgments read (none is in `corpus/`):
* For the conflict: Gaughran v. the United Kingdom (45245/15, 13 February 2020), §§ 88, 94 to 98: indefinite retention of the DNA profile, fingerprints and photograph of a convicted person, without regard to the seriousness of the offence or the
  continuing need and without a real review, breaches čl. 8; § 81: to keep a DNA profile without end is more than to keep it for life.
* Against it: Minter v. the United Kingdom (62964/14, decision notified on 1 June 2017), §§ 52 to 57: a duty of sexual offenders to notify the police without limit of time was necessary, given the gravity of the harm; the Court relied there also on the
  review after fifteen years (§§ 53, 56), which R does not have. Minter was about notification, not about DNA.

So the theorem supposes that in the witness's case it is not necessary, and nothing collides if it is (`no_collision_if_necessary`).
-/

namespace BihLaw.Findings.Bih4189

open BihLaw

/-- An entry of the register at the moment when the unit asks itself whether to go on keeping it. -/
structure Entry where
  /-- finally convicted of an offence of R čl. 3, 4 or 5, and entered -/
  enteredUnderArt3to5 : Bool
  /-- the person is alive: the right of čl. 8 is theirs -/
  alive : Bool
  /-- full years since the sentence was served -/
  yearsSinceSentence : Nat
  /-- another offence of čl. 3 to 5 since then -/
  offendedAgain : Bool
  /-- the entry holds the DNA profile (čl. 6 st. 1 tač. 13) -/
  holdsDna : Bool
  deriving Repr

/-- Whether the unit goes on keeping the data. -/
abbrev Keeps := Bool

def registerSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Zakon o posebnom registru lica pravosnažno osuđenih za krivična djela seksualne zloupotrebe i iskorištavanja djece"
    gazette := "Službeni glasnik Republike Srpske 28/23", article }

def conventionSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Konvencija za zaštitu ljudskih prava i osnovnih sloboda",
    gazette := "Službeni glasnik BiH 6/99 (text read: Council of Europe, Bosnian translation)", article }

/-- `Holds`: to go on keeping this entry is necessary in a democratic society for an aim of čl. 8 st. 2. -/
def necessary : OpenTerm Entry :=
  { term := "neophodna mjera u demokratskom društvu", source := conventionSource "čl. 8 st. 2"
    decidedBy := "the courts applying the Convention, in the last instance the European Court of Human Rights"
    why := "the Convention lists the aims but gives no measure of necessity" }

/-- R čl. 7 st. 3 (quoted above). Condition: the person is entered under čl. 3 to 5. Compliant: the data are kept, at every time. -/
def keepForEver : Norm Entry Keeps :=
  { source := registerSource "čl. 7 st. 3"
    scope := fun s => s.enteredUnderArt3to5 = true
    deontic := .duty fun _ c => c = true }

/-- Convention čl. 8 (quoted above), for a public authority that stores data on a living person. Exception: a measure laid down by law and necessary (st. 2). Compliant: the data are not kept any longer. Priority: Constitution of BiH čl. II st. 2. -/
def privateLife : Norm Entry Keeps :=
  { source := conventionSource "čl. 8"
    scope := fun s => s.alive = true
    exceptions := [{ source := conventionSource "čl. 8 st. 2", holds := fun s => necessary.Holds s }]
    outranks := fun src => src.rank ≠ .constitution
    deontic := .duty fun _ c => c = false }

/-- Thirty years after the sentence, no new offence, DNA profile on file. -/
def witness : Entry := ⟨true, true, 30, false, true⟩

theorem privateLife_applies {s : Entry} (ha : s.alive = true) (h : ¬ necessary.Holds s) : privateLife.applies s := by
  refine ⟨ha, ?_⟩
  intro e he
  simp only [privateLife, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact h

/-- The collision for every living person whose entry is not necessary any more, whatever the offence, the time or the data. -/
theorem collide (s : Entry) (he : s.enteredUnderArt3to5 = true) (ha : s.alive = true) (h : ¬ necessary.Holds s) :
    Collide keepForEver privateLife s := by
  refine ⟨Norm.applies_of_no_exceptions rfl he, privateLife_applies ha h, ?_⟩
  intro c hc
  exact Bool.noConfusion (hc.1.symm.trans hc.2)

/-- The witness in words: a person convicted once, as a young adult, of showing pornography to a child (Krivični zakonik čl. 177, listed in R čl. 3 st. 1 tač. 7) has served the sentence. Thirty years later there has been no other offence, and the
duties of R čl. 13 to 15 ended ten years ago. Čl. 7 st. 3 orders the unit to go on keeping the address, photographs and DNA profile. If that is not necessary in a democratic society in this case, čl. 8 of the Convention forbids it.
The two are of different legal orders and neither gives way by its own words. -/
theorem conflict (h : ¬ necessary.Holds witness) : GenuineConflict keepForEver privateLife :=
  ⟨witness, collide witness rfl rfl h, unsettled_of_order_ne (fun hj => Jurisdiction.noConfusion hj) (fun hy => hy) (fun hy => hy)⟩

/-- The Convention is the norm to apply (Constitution of BiH čl. II st. 2); that does not cure the law. -/
theorem convention_superior : PrevailsBy .superior privateLife keepForEver :=
  ⟨Or.inr (Or.inr fun h => Rank.noConfusion h), fun h => h⟩

/-! ## Controls -/

/-- Where keeping the entry is necessary, nothing collides. -/
theorem no_collision_if_necessary (s : Entry) (h : necessary.Holds s) : ¬ Collide keepForEver privateLife s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩

/-- The reading not taken: a clear line drawn by a law for this kind of offence is enough by itself. -/
def privateLifeIfLineSuffices : Norm Entry Keeps :=
  { privateLife with exceptions := [{ source := conventionSource "čl. 8 st. 2", holds := keepForEver.scope }] }

theorem no_collision_if_line_suffices (s : Entry) : ¬ Collide keepForEver privateLifeIfLineSuffices s :=
  fun hc => not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, hc.1.1⟩ hc

/-- After the person's death čl. 8 is not applied here, though the law still orders the data kept. -/
theorem no_collision_after_death (s : Entry) (h : s.alive = false) : ¬ Collide keepForEver privateLife s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1)

end BihLaw.Findings.Bih4189
