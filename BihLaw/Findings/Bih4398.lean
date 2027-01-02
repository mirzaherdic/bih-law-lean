import BihLaw.Defeasible

/-!
# BIH-4398: a list of named persons granted a right that rests on an illness or disability: may be published on the internet without consent (Tuzlanski kanton, law on veterans' supplementary rights čl. 56) vs processing of health data is forbidden (state Zakon o zaštiti ličnih podataka čl. 11 st. 1)

Formalized in MH-3754. The result rests on two open terms and on the readings named below.

**The cantonal law** (Cyrillic, Službene novine Tuzlanskog kantona 8/26). Čl. 56 st. 2: the bodies that decide 'у циљу транспарентности рада … могу вршити објаву листа лица која су остварила право по овом закону са личним подацима и одобреним
износима на службеној интернет страници Министарства, на огласним плочама Кантона …'. St. 1: 'могу се без претходних сагласности носиоца података објављивати лични подаци, а у складу са чланом 6. став (1) тачка а) Закона о заштити
личних података („Службени гласник Босне и Херцеговине”, бр. 49/06 и 76/11)'. Čl. 9: 'Ратни војни инвалид има право на све лијекове … који су неопходни за лијечење рана, повреда, озљеда, болести или погоршања болести'.

**The data law** (Službeni glasnik BiH 12/25). Čl. 11 st. 1: 'obrada … podataka o zdravlju … je zabranjena'. Čl. 4 tač. s: a datum on health is one 'u vezi s fizičkim ili mentalnim zdravljem fizičkog lica, uključujući pružanje zdravstvenih
usluga, koji daje informacije o njegovom zdravstvenom stanju'; tač. c: processing includes 'otkrivanje … širenjem ili stavljanjem na raspolaganje'. Čl. 5 st. 1: automated processing, or data in a filing system.

**Health data.** A list headed as one of persons granted medicines for an illness or injury (čl. 9) tells of each named person that they are treated for one. A list that does not show for what the sum was granted may tell nothing of
health: it is outside the ban (`no_collision_if_nothing_on_health`). The claim is only about lists that do.

**The exceptions of čl. 11 st. 2.** Consent (a), data the person made public (e), vital interests (c), an association's own members (d), legal claims (f), public health (i), archives and statistics (j) do not fit the witness. Tač. h asks with
st. 3 that the data are handled by persons bound to professional secrecy, which an open list is not. Left are
* tač. g: necessary 'za potrebe značajnog javnog interesa, na osnovu zakona koji je proporcionalan legitimnom cilju i kojim se poštuje suština prava … i osiguravaju primjerene i posebne mjere';
* tač. b: necessary for rights in 'socijalne zaštite, u mjeri u kojoj je to propisano zakonom … u skladu s posebnim zakonom kojim se propisuju odgovarajuće mjere zaštite'.
Čl. 56 is a law and names transparency as its aim, so the law is not simply missing. It names no special category and no safeguard. Whether it has the quality asked for, and whether names on the internet are necessary, is weighed by a
body: an `OpenTerm` for each point. The theorem supposes the answer is no for the witness.

**Čl. 56 as a clause that gives way?** Its heading reads 'Коришћење личних података према Закону о заштити личних података', and st. 1 speaks of accordance with one point of the law of 2006, which let data be processed without
consent. That names the ground the canton relied on, not a general proviso that the data law goes first; st. 2 has no such words. An inference: on the other reading the pair is settled for the data law (`settled_if_clause_gives_way`).

**Dates.** The data law is applied from 5. 10. 2025 (čl. 120). Čl. 116 st. 2 gives controllers until 8. 3. 2027 for processing already begun: an exception. Čl. 116 st. 1 tells lawmakers to align other laws and suspends nothing.

**Priority.** Two legal orders and no clause between them.
-/

namespace BihLaw.Findings.Bih4398

open BihLaw

/-- A list of persons who obtained a right, before its publication. -/
structure NameList where
  /-- the day of publication, YYYYMMDD -/
  day : Nat
  /-- this processing began before the data law applied (čl. 116 st. 2) -/
  begunBefore : Bool
  /-- it lists persons who obtained a right under the cantonal law, drawn up by a body of čl. 53 or 54 -/
  ofBeneficiaries : Bool
  /-- the persons can be identified (data law čl. 4 tač. a, b) -/
  named : Bool
  /-- processed by computer or part of a filing system (čl. 5 st. 1) -/
  automatedOrFiled : Bool
  /-- it shows that the persons are ill, injured or disabled (čl. 4 tač. s) -/
  showsHealth : Bool
  /-- all persons expressly consented (čl. 11 st. 2 tač. a) -/
  consent : Bool
  /-- necessary for vital interests of persons who cannot consent (tač. c) -/
  vitalInterest : Bool
  /-- a non-profit organisation's own members, nothing disclosed outside (tač. d) -/
  ownMembers : Bool
  /-- all persons manifestly made these data public themselves (tač. e) -/
  madePublic : Bool
  /-- necessary for a legal claim, or a court acts as a court (tač. f) -/
  claimOrCourt : Bool
  /-- for care, under professional secrecy (tač. h with st. 3), or for public health (tač. i) -/
  careUnderSecrecy : Bool
  /-- for archives, research or statistics (tač. j) -/
  archiveOrStatistics : Bool
  deriving Repr

/-- Whether the list is published on the Ministry's site. -/
abbrev Published := Bool

def dataLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti ličnih podataka", gazette := "Službeni glasnik BiH 12/25", article }

def cantonalSource : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law
    act := "Закон о допунским правима бранилаца и чланова њихових породица"
    gazette := "Službene novine Tuzlanskog kantona 8/26 – treći prečišćeni tekst", article := "čl. 56 st. 1, 2" }

/-- `Holds`: publishing this list is necessary for a significant public interest, and čl. 56 is a law of the quality tač. g asks for. -/
def publicInterestLaw : OpenTerm NameList :=
  { term := "neophodna za potrebe značajnog javnog interesa, na osnovu zakona koji je proporcionalan legitimnom cilju i kojim se poštuje suština prava na zaštitu ličnih podataka i osiguravaju primjerene i posebne mjere"
    source := dataLaw "čl. 11 st. 2 tač. g"
    decidedBy := "the Agency for personal data protection, under court review"
    why := "necessity, proportion and the sufficiency of safeguards are weighed case by case; čl. 56 names transparency and no safeguard" }

/-- `Holds`: publishing this list is necessary for rights in social protection, and čl. 56 is a law with the safeguards tač. b asks for. -/
def socialProtectionLaw : OpenTerm NameList :=
  { term := "neophodna radi izvršavanja obaveza i ostvarivanja posebnih prava … u oblasti … socijalne zaštite, u mjeri u kojoj je to propisano zakonom … u skladu s posebnim zakonom kojim se propisuju odgovarajuće mjere zaštite"
    source := dataLaw "čl. 11 st. 2 tač. b"
    decidedBy := "the Agency for personal data protection, under court review"
    why := "the law gives no measure for what is necessary or which safeguards suffice" }

/-- Cantonal čl. 56 st. 2 with st. 1 (quoted above). Condition: a list of persons who obtained a right. Allowed: publishing it, without consent. -/
def mayPublish : Norm NameList Published :=
  { source := cantonalSource
    scope := fun s => s.ofBeneficiaries = true
    deontic := .permission fun _ c => c = true }

/-- Data law čl. 116 st. 2 (quoted above). -/
def alignment : Exception NameList :=
  { source := dataLaw "čl. 116 st. 2", holds := fun s => s.begunBefore = true ∧ s.day ≤ 20270308 }

def exceptions : List (Exception NameList) :=
  [ alignment,
    { source := dataLaw "čl. 11 st. 2 tač. a", holds := fun s => s.consent = true },
    { source := dataLaw "čl. 11 st. 2 tač. b", holds := socialProtectionLaw.Holds },
    { source := dataLaw "čl. 11 st. 2 tač. c", holds := fun s => s.vitalInterest = true },
    { source := dataLaw "čl. 11 st. 2 tač. d", holds := fun s => s.ownMembers = true },
    { source := dataLaw "čl. 11 st. 2 tač. e", holds := fun s => s.madePublic = true },
    { source := dataLaw "čl. 11 st. 2 tač. f", holds := fun s => s.claimOrCourt = true },
    { source := dataLaw "čl. 11 st. 2 tač. g", holds := publicInterestLaw.Holds },
    { source := dataLaw "čl. 11 st. 2 tač. h, i", holds := fun s => s.careUnderSecrecy = true },
    { source := dataLaw "čl. 11 st. 2 tač. j", holds := fun s => s.archiveOrStatistics = true } ]

/-- Data law čl. 11 st. 1 (quoted above). Conditions: the law is applied on that day; personal data, by computer or in a filing system; they show health. Compliant: the list is not published. -/
def ban : Norm NameList Published :=
  { source := dataLaw "čl. 11 st. 1"
    enacted := 20250308
    scope := fun s => 20251005 ≤ s.day ∧ s.named = true ∧ s.automatedOrFiled = true ∧ s.showsHealth = true
    exceptions := exceptions
    deontic := .duty fun _ c => c = false }

/-- A list first drawn up and published in November 2026. -/
def witness : NameList :=
  { day := 20261116, begunBefore := false, ofBeneficiaries := true, named := true, automatedOrFiled := true, showsHealth := true, consent := false, vitalInterest := false, ownMembers := false, madePublic := false
    claimOrCourt := false, careUnderSecrecy := false, archiveOrStatistics := false }

theorem ban_applies (hb : ¬ socialProtectionLaw.Holds witness) (hg : ¬ publicInterestLaw.Holds witness) : ban.applies witness := by
  refine ⟨⟨by decide, rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [ban, exceptions, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  · exact fun h => Bool.noConfusion h.1
  all_goals first
    | exact hb
    | exact hg
    | exact fun h => Bool.noConfusion h

/-- The witness in words: in November 2026 the Ministry wants to put on its site, for the first time, a list of the war invalids granted money for medicines against an illness from their service (čl. 9), with names and sums. Nobody was asked.
Čl. 56 lets it; čl. 11 st. 1 of the data law forbids it, if čl. 56 is not a law of the quality tač. b and g ask for or the publication is not necessary. -/
theorem conflict (hb : ¬ socialProtectionLaw.Holds witness) (hg : ¬ publicInterestLaw.Holds witness) : GenuineConflict mayPublish ban :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, ban_applies hb hg, true, rfl, fun h => Bool.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- If čl. 56 is such a law and the publication necessary, nothing collides. -/
theorem no_collision_if_law_suffices (s : NameList) (h : socialProtectionLaw.Holds s ∨ publicInterestLaw.Holds s) : ¬ Collide mayPublish ban s := by
  refine not_collide_of_defeated_right ?_
  rcases h with h | h
  · exact ⟨{ source := dataLaw "čl. 11 st. 2 tač. b", holds := socialProtectionLaw.Holds }, by simp [ban, exceptions], h⟩
  · exact ⟨{ source := dataLaw "čl. 11 st. 2 tač. g", holds := publicInterestLaw.Holds }, by simp [ban, exceptions], h⟩

theorem no_collision_if_consent (s : NameList) (h : s.consent = true) : ¬ Collide mayPublish ban s :=
  not_collide_of_defeated_right ⟨{ source := dataLaw "čl. 11 st. 2 tač. a", holds := fun s => s.consent = true }, by simp [ban, exceptions], h⟩

/-- Lists that continue a processing begun before October 2025 are covered until 8. 3. 2027. -/
theorem no_collision_while_aligning (s : NameList) (h : alignment.holds s) : ¬ Collide mayPublish ban s :=
  not_collide_of_defeated_right ⟨alignment, by simp [ban, exceptions], h⟩

/-- A list that tells nothing of health is outside čl. 11. -/
theorem no_collision_if_nothing_on_health (s : NameList) (h : s.showsHealth = false) : ¬ Collide mayPublish ban s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.2.2.2)

/-- The reading not taken: the heading and st. 1 of čl. 56 make the power give way to the data law. -/
def mayPublishWithinDataLaw : Norm NameList Published := { mayPublish with yields := fun src => src = dataLaw "čl. 11 st. 1" }

/-- On that reading the pair is settled for the data law. -/
theorem settled_if_clause_gives_way : Settled ban mayPublishWithinDataLaw := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact Jurisdiction.noConfusion h.1
  | posterior => exact Jurisdiction.noConfusion h.1
  | superior =>
    rcases h.1 with h | h | h
    · exact Jurisdiction.noConfusion h.1
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express =>
    cases h with
    | inl h => exact h
    | inr h => exact h.1

end BihLaw.Findings.Bih4398
