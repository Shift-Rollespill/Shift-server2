// Replikkene til Nicklas. Ny karakter: kopier denne filen til <id>.js og skriv om tekstene.
//
// Alle replikker kan være en liste. Da velges en tilfeldig hver gang, så han ikke
// sier det samme hele tiden. En replikk er enten tekst, eller en funksjon som får
// inn det den trenger (antall, navn osv.) og returnerer teksten.
window.Characters = window.Characters || {};

window.Characters.nicklas = {
  // Første gang du snakker med ham
  greet: [
    "Hva vil du? Folk kommer ikke helt ut hit for å prate om været.",
    "Du har gått deg vill, eller? Nei? Da får du ha en god grunn til å stå i trailern min.",
    "Sakte nå. Ingen brå bevegelser. Hva er det du vil?",
    "Hvem sendte deg hit? ... Samma det. Hva vil du?",
    "Å nei. Ikke du igjen. Eller, er det første gang? Dere ser helt like ut alle sammen.",
    "Jeg hører deg puste helt herfra. Si hva du vil, og la meg være i fred.",
    "Hvis du selger noe, er svaret nei. Hvis du kjøper noe, kan vi snakkes.",
    "Står du der lenge nok, begynner jeg å ta betalt for det. Hva vil du?",
  ],
  // Når du har jobbet en del for ham (rykte-nivå 3 og 4) er han litt mindre sur
  greetByRep: {
    3: [
      "Å, det er deg. Greit. Du er en av de få som faktisk gjør det jeg ber om.",
      "Der er du. Jeg hadde nesten håpet du skulle komme. Nesten.",
      "Du igjen. Det er ... ikke så ille, egentlig. Ikke si det til noen.",
    ],
    4: [
      "Min høyre hånd! Ikke bli kjepphøy av det, men du er den eneste jeg stoler på.",
      "Endelig noen som kan noe. Sett deg, eller ikke. Hva trenger du?",
      "Der er favoritten min. Ikke smil, det ødelegger stemningen.",
    ],
  },

  // Når du går tilbake til start i samme samtale
  again: [
    "Var det noe mer, eller skal du bare stå der og glo?",
    "Noe mer? Jeg har ikke hele kvelden.",
    "Fortsatt her? Si det du vil, da.",
    "Og? Spytt ut.",
    "Du har det tydeligvis ikke travelt. Det har jeg.",
  ],

  ready: [
    "Der er du jo. Tingene dine er ferdige. Jeg har latt være å selge dem til noen andre, så du kan takke meg.",
    "Tingene dine er klare. De har ligget her og tatt opp plass lenge nok.",
    "Endelig. Jeg holdt på å kaste det du hadde liggende her. Det er ferdig.",
    "Ferdig, ja. Ta det og forsvinn, før jeg ombestemmer meg.",
  ],
  deliverPrompt: [
    "Ferdig? Kjør bilen helt hit, så sjekker jeg eskene. Ligger det noe løst, eller mangler det noe, så merker jeg det.",
    "Er alt i eskene? Kjør bilen inntil, så tar jeg en titt. Og nei, jeg stoler ikke på deg.",
    "Tilbake allerede? Sett bilen her, så får vi se om du faktisk har gjort jobben.",
  ],
  inProgress: [
    (job, area) => `Hvorfor står du her? Jeg ser ${job.loaded} av ${job.total} ${job.rawLabel} hentet. Du mangler ${job.total - job.loaded} i ${area.label}. Kartet ditt virker, eller?`,
    (job, area) => `${job.loaded} av ${job.total}? Det er ikke ferdig. ${area.label} venter fortsatt på deg.`,
    (job, area) => `Du er ikke ferdig, og du vet det. ${job.total - job.loaded} igjen i ${area.label}. Kjør.`,
  ],
  otherJob: [
    "Du jobber jo for noen andre nå. Bli ferdig med det først.",
    "Du har allerede en jobb. Jeg deler ikke på arbeidskraften min.",
  ],

  equipment: [
    (list) => `Utstyr, ja. Selvfølgelig. Jeg lager ${list}. Ting du ikke får kjøpt på Jernia, og ting du aldri har fått av meg. Skjønner? Hva er du ute etter?`,
    (list) => `Jeg har ${list}. Kvalitet, ikke kinaskrot. Hva skal du ha?`,
    (list) => `Utstyr koster. Jeg har ${list}. Si hva du vil ha, så sier jeg hva det koster deg.`,
  ],
  equipmentAgain: [
    (list) => `Hva annet? Jeg har ${list}. Det er det. Jeg driver ikke et kjøpesenter.`,
    (list) => `Det står ikke noe nytt på hylla siden sist. ${list}. Velg.`,
    (list) => `Fortsatt bare ${list}. Jeg tryller ikke frem ting.`,
  ],
  price: [
    (pitch, price) => `${pitch} Det koster deg ${price}.`,
    (pitch, price) => `${pitch} Prisen er ${price}. Ingen pruting.`,
    (pitch, price) => `${pitch} ${price[0].toUpperCase() + price.slice(1)}, og ikke en krone mindre.`,
  ],
  noCredit: [
    "Da får du skaffe pengene først. Jeg gir ikke kreditt. Sist noen skyldte meg penger, flyttet han til Paleto. I en fryseboks.",
    "Ingen penger, ingen vare. Det er ikke så vanskelig å forstå.",
    "Kom tilbake når lommeboka di har vokst. Jeg driver ikke veldedighet.",
  ],
  missingMaterials: [
    (what) => `Mangler du ${what}? Typisk. Alle vil ha, ingen vil jobbe. Men greit, jeg setter deg i arbeid, så tjener du det selv.`,
    (what) => `Du har ikke ${what}. Selvfølgelig ikke. Heldigvis for deg har jeg en jobb.`,
    (what) => `${what[0].toUpperCase() + what.slice(1)} vokser ikke på trær. Du får jobbe for det.`,
  ],
  alsoMoney: [
    " Og pengene får du skaffe selv. Jeg er ingen bank.",
    " Penger må du finne selv. Jeg låner ikke ut.",
  ],

  // Etter en jobb vil han ikke gi deg en ny på en stund
  cooldown: [
    (min) => `Nei. Bilen må vaskes, og jeg gidder ikke. Kom tilbake om ${min} minutter.`,
    (min) => `Leverandøren min har ikke ringt tilbake. Til han gjør det, har jeg ingenting til deg. Prøv igjen om ${min} minutter.`,
    (min) => `Jeg har vondt i ryggen, og det er din skyld. Gi meg ${min} minutter, og ikke mas.`,
    (min) => `Hunden min har spist nøkkelen til lageret. Igjen. Kom tilbake om ${min} minutter.`,
    (min) => `Du har allerede fått en jobb i dag. Jeg kan ikke ha deg rennende her hele tiden, folk begynner å lure. ${min} minutter.`,
    (min) => `Radioen min spiller bare dansebandmusikk og jeg er i dårlig humør. Kom igjen om ${min} minutter.`,
    (min) => `Kona mi ringte. Ikke spør. Kom tilbake om ${min} minutter.`,
    (min) => `Jeg har akkurat satt på kaffe, og den er viktigere enn deg. ${min} minutter.`,
    (min) => `Politiet kjørte forbi for litt siden. Vi tar det rolig en stund. ${min} minutter.`,
  ],
  // Du ber om ny jobb mens han fortsatt lager materialene fra forrige
  stillWorking: [
    (min) => `Jeg har ikke engang blitt ferdig med det forrige du kom med. Ett lass om gangen. Kom tilbake om ${min} minutter.`,
    (min) => `Ser du ikke at jeg sitter her og jobber? Materialene dine er ferdige om ${min} minutter. Da snakker vi.`,
    (min) => `Ny jobb? Du er grådig. Jeg lager fortsatt dine ting. ${min} minutter.`,
    (min) => `Jeg har to hender, ikke fire. Bli ferdig med denne runden først. ${min} minutter.`,
  ],
  // Materialene er klare, men ikke hentet
  collectFirst: [
    "Tingene dine ligger her og tar opp plass. Hent dem før du ber om mer.",
    "Først henter du det som er ditt. Så kan vi snakke om ny jobb.",
    "Jeg er ikke et lager. Ta med deg det som er ferdig først.",
  ],
  workIntro: [
    "Arbeid har jeg nok av. Det er ikke pent, og det er ikke lovlig, men det lønner seg. Hva trenger du å tjene?",
    "Jobb, ja? Greit. Det er skittent, men du ser ikke ut som du er redd for litt skitt. Hva trenger du?",
    "Jeg har alltid noe som må gjøres. Hva er det du trenger å få tak i?",
  ],
  workAgain: [
    (list) => `Noe annet, ja. Jeg har ${list}. Velg en, jeg har ikke hele dagen.`,
    (list) => `Du er kresen, du. ${list}. Det er det jeg har.`,
    (list) => `Det er ${list}. Ta en, eller gå.`,
  ],
  hasTool: [
    "Verktøyet har du allerede, ser jeg.",
    "Du har verktøyet, i det minste. Det er en start.",
    "Bra, du har med deg det du trenger. Det overrasker meg.",
  ],
  needTool: [
    (tool) => `Du trenger en ${tool}, og det har du ikke. Jernia selger det.`,
    (tool) => `Uten en ${tool} kommer du ingen vei. Jernia, nå.`,
    (tool) => `Har du tenkt å gjøre det med bare nevene? Skaff deg en ${tool} på Jernia.`,
  ],

  rulesTitle: "Slik vil Nicklas ha det",
  rules: [
    (raw) => `Én ting før du drar. I bagasjerommet ligger det esker. Alt du henter skal oppi dem: ta en eske ut, legg ${raw} oppi, og sett den tilbake i bagasjerommet. Kommer du hit med ting slengt løst rundt i bilen, får du snu og ordne det først. Jeg liker å ha styr på tingene mine.`,
    (raw) => `Hør her. ${raw[0].toUpperCase() + raw.slice(1)} skal i eskene i bagasjerommet. Ikke løst i bilen, ikke i lommene dine. I eskene. Jeg sjekker.`,
    (raw) => `Bak i bilen ligger det esker. Alle ${raw} skal oppi dem, pent og pyntelig. Rot, og du får kjøre tilbake og ordne det.`,
  ],
  started: [
    "Bilen står ute, nøklene har du. Eskene ligger bak. Og får bilen min en eneste ny bulk, så får du en matchende.",
    "Nøklene. Bilen. Eskene ligger bak. Kjør pent, den er dyrere enn deg.",
    "Av gårde. Og nei, du får ikke låne bilen til noe annet etterpå.",
    "Bilen står klar. Ikke rør radioen, den står på riktig kanal.",
  ],
  delivered: [
    (d) => `Ikke verst, for å være deg. Gi meg ${d.minutes} minutter, så har jeg gjort ${d.rawLabel} om til ${lc(d.label)}. Og ikke kom og mas om mer arbeid med en gang, jeg trenger en pause fra trynet ditt.`,
    (d) => `Greit. Jeg har ${lc(d.label)} klart om ${d.minutes} minutter. Gå og gjør noe annet så lenge.`,
    (d) => `Alt er der. Overraskende. Kom tilbake om ${d.minutes} minutter, så har jeg ${lc(d.label)} til deg.`,
    (d) => `Ja, ja. Det holder. ${d.minutes} minutter, så er ${lc(d.label)} klart. Og ikke still deg her og vent.`,
  ],
  cleanBonus: [
    " Og du rotet ikke til noe denne gangen. Uvant. Du får litt ekstra, ikke venn deg til det.",
    " Ryddig jobb. Jeg legger på litt ekstra. Ikke fortell det til noen.",
    " Ingen tabber i dag. Det fortjener en liten bonus. En liten en.",
  ],
  repUp: [
    (name) => ` Forresten: du begynner å bli ${lc(name)} her i gården. Ikke la det gå til hodet på deg.`,
    (name) => ` Og du, du kan kalle deg ${lc(name)} nå. Jeg sa ikke at jeg liker deg.`,
  ],
  waiting: [
    (min) => `Ser det ut som det er klart? Gi meg ${min} minutter til, og slutt å stå og puste meg i nakken.`,
    (min) => `Nei. ${min} minutter til. Det går ikke fortere av at du maser.`,
    (min) => `Tålmodighet. ${min} minutter. Gå og kjøp deg en pølse eller noe.`,
  ],

  collected: [
    (list) => `Her. ${list}. Tell etter hvis du vil, men det fornærmer meg.`,
    (list) => `${list[0].toUpperCase() + list.slice(1)}. Alt sammen. Ta det og gå.`,
    (list) => `Værsågod. ${list}. Ikke si at jeg aldri har gitt deg noe.`,
  ],
  collectedRest: [" Resten får du når du har plass.", " Resten ligger her til du har plass i lommene."],
  noRoom: [
    "Du har ikke plass til noe av det. Hva har du i lommene, egentlig? Rydd, og kom tilbake.",
    "Lommene dine er fulle. Kom tilbake når du har ryddet.",
  ],
  crafted: [
    "Her. Og hvis noen spør, har du aldri sett meg. Jeg vet hvor du parkerer.",
    "Ferdig. Den har du ikke fått av meg. Skjønner?",
    "Værsågod. Bruk den fornuftig. Eller ikke, det er ikke mitt problem.",
  ],

  confirmCancel: [
    "Gir du opp allerede? Da tar jeg bilen tilbake, og du får ingenting. Ikke at jeg forventet noe annet.",
    "Så du vil slutte? Bilen tilbake, og du står igjen med ingenting. Sikker?",
  ],
  cancelled: [
    "Tenkte meg det. Kom tilbake når du har vokst ut av bleiene.",
    "Typisk. Bilen tilbake. Ha en fin dag, eller ikke.",
    "Jeg skal ikke si jeg er skuffet. Jeg forventet ikke noe.",
  ],
};
