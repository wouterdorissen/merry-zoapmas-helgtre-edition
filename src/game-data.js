export const STAGES=[
 {id:'start',title:'Startlocatie',arrivedTitle:'Startlocatie',kind:'start',navigateText:'Zorg dat je hier ten laatste om 18:00 uur bent.',arrivedText:'Ga binnen in het cafetaria een pintje drinken indien het nog geen 18:00 uur is. Als het 18:00 uur is, moet je meteen vertrekken.'},
 {id:'bak',title:'Volgende locatie',arrivedTitle:'One for the Road',kind:'search',navigateText:'Volg het kompas. Wat je zoekt blijft nog even geheim.',arrivedText:'Er ligt iets verborgen in de buurt. Vind het, neem één flesje en laat de rest van het mysterie intact.'},
 {id:'marijn',title:'Volgende locatie',arrivedTitle:'Basketstop',kind:'basket',navigateText:'Volg het kompas naar de volgende locatie.',arrivedText:'Je krijgt vijf worpen. De spelleiding registreert hoeveel keer je scoort. Elke goal is 10 punten waard.'},
 {id:'kerk',title:'Volgende locatie',arrivedTitle:'Sint-Trudokerk',kind:'quiz',navigateText:'Volg het kompas naar de volgende locatie.',arrivedText:'Je bent er. Wacht hier even op de spelleiding.'},
 {id:'swa',title:'Volgende locatie',arrivedTitle:'Frituur Swa',kind:'pause',navigateText:'Volg het kompas. De bestemming blijft nog even geheim.',arrivedText:"Hier gaan we eten. Swa'kes Kerststengels wachten op je, samen met een mekker Duvelke."},
 {id:'terdolen',title:'Volgende locatie',arrivedTitle:'Kasteel Ter Dolen',kind:'quiz',navigateText:'Volg het kompas naar de volgende locatie.',arrivedText:'Je bent aan het kasteel. Wacht hier even op de spelleiding.'},
 {id:'eikendreef',title:'Volgende locatie',arrivedTitle:'Eikendreef',kind:'hunt',navigateText:'Volg het kompas naar de volgende locatie.',arrivedText:'Verzamel in het midden van de dreef en wacht op de gezamenlijke aftelling.'},
 {id:'sporthal',title:'Volgende locatie',arrivedTitle:'Sporthal',kind:'finish',navigateText:'Volg het laatste kompas naar de afsluiter.',arrivedText:'Je hebt de volledige route voltooid.'}
]
export const QUIZZES={
 3:[
  {question:'In welk jaar begon de bouw van de huidige Sint-Trudokerk van Helchteren?',correct:1,answer:'1890',explanation:'De huidige neogotische Sint-Trudokerk werd vanaf 1890 gebouwd.'},
  {question:'In welk jaar fuseerden Houthalen en Helchteren?',correct:2,answer:'1977',explanation:'Houthalen en Helchteren werden op 1 januari 1977 één gemeente.'},
  {question:'In welk jaar verloor het oude gemeentehuis van Helchteren zijn functie door de gemeentefusie?',correct:2,answer:'1977',explanation:'Door de fusie van 1977 verloor het gebouw zijn functie als zelfstandig gemeentehuis.'},
  {question:'Waarvoor werd de roepsteen vroeger gebruikt?',correct:1,answer:'Om nieuws door de belleman bekend te maken',explanation:'De belleman ging op de steen staan zodat zijn berichten beter hoorbaar waren.'},
  {question:'Hoeveel kost voorlopig één Duvel in het Torenhof?',correct:2,answer:'€4,00',explanation:'Voor het spel rekenen we voorlopig met €4,00.'},
  {question:'Hoeveel kost een filet pur in Den Noordkant?',correct:2,answer:'€42,40',explanation:'De opgegeven prijs voor een filet pur is €42,40.'}
 ],
 5:[
  {question:'Uit welk jaar dateert de eerste bekende vermelding van Ter Dolen?',correct:1,answer:'1282',explanation:'De eerste bekende schriftelijke vermelding van Ter Dolen dateert uit 1282.'},
  {question:'Welke functie had Ter Dolen in de middeleeuwen voor de abten van Sint-Truiden?',correct:1,answer:'Zomerresidentie en toevluchtsoord',explanation:'Het domein diende als verblijf en veilige toevlucht voor de abten van Sint-Truiden.'},
  {question:'Uit welke eeuw dateert het huidige kasteel van Ter Dolen?',correct:2,answer:'16de eeuw',explanation:'De kern van het huidige kasteel dateert uit de 16de eeuw.'},
  {question:'In welk jaar opende de moderne brouwerij Ter Dolen?',correct:2,answer:'1994',explanation:'De kasteelbrouwerij startte haar productie in 1994.'},
  {question:'Hoe groot is de capaciteit van de brouwketel van Ter Dolen per brouwsel?',correct:2,answer:'25 hectoliter',explanation:'Per brouwsel kan de installatie ongeveer 25 hectoliter produceren.'}
 ]
}
export const RANKS=[{min:100,icon:'🏆',name:'Top Classic Zoaper'},{min:70,icon:'😈',name:'Team Duvel'},{min:50,icon:'🍺',name:'Halve laiter'},{min:30,icon:'🍽️',name:'Dagschotel'},{min:10,icon:'💧',name:'Spavela-inker'},{min:0,icon:'🥴',name:'0.0 slecht zoaperke'}]
export const rankFor=score=>RANKS.find(rank=>score>=rank.min)
export function distanceMetres(a,b){if(!a||!b||a.lat==null||b.lat==null)return null;const r=v=>v*Math.PI/180,dLat=r(b.lat-a.lat),dLng=r(b.lng-a.lng),h=Math.sin(dLat/2)**2+Math.cos(r(a.lat))*Math.cos(r(b.lat))*Math.sin(dLng/2)**2;return Math.round(6371000*2*Math.atan2(Math.sqrt(h),Math.sqrt(1-h)))}
export function bearing(a,b){if(!a||!b)return 0;const r=v=>v*Math.PI/180,y=Math.sin(r(b.lng-a.lng))*Math.cos(r(b.lat)),x=Math.cos(r(a.lat))*Math.sin(r(b.lat))-Math.sin(r(a.lat))*Math.cos(r(b.lat))*Math.cos(r(b.lng-a.lng));return(Math.atan2(y,x)*180/Math.PI+360)%360}
