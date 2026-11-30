export const STAGES=[
 {id:'start',icon:'🚲',title:'Startlocatie',kind:'start',text:'Ga binnen in het cafetaria een pintje drinken indien het nog geen 18:00 uur is. Als het 18:00 uur is, moet je meteen vertrekken.'},
 {id:'bak',icon:'🍺',title:'One for the Road',kind:'search',text:'Er ligt iets verborgen in de buurt. Vind het, neem één flesje en laat de rest van het mysterie intact.'},
 {id:'marijn',icon:'📍',title:'Volgende locatie',kind:'basket',text:'Je krijgt vijf worpen. De spelleiding registreert hoeveel keer je scoort. Elke goal is 10 punten waard.'},
 {id:'kerk',icon:'⛪',title:'Volgende locatie',kind:'quiz',text:'Wacht hier op de spelleiding.'},
 {id:'swa',icon:'🍟',title:'Volgende locatie',kind:'pause',text:'Volg het kompas. De bestemming blijft nog even geheim.'},
 {id:'terdolen',icon:'🏰',title:'Volgende locatie',kind:'quiz',text:'Wacht hier op de spelleiding.'},
 {id:'eikendreef',icon:'🌲',title:'Volgende locatie',kind:'hunt',text:'Verzamel in het midden van de dreef en wacht op de gezamenlijke aftelling.'},
 {id:'sporthal',icon:'🏁',title:'Eindlocatie',kind:'finish',text:'Volg het laatste kompas naar de afsluiter.'}
]
export const RANKS=[{min:100,icon:'🏆',name:'Top Classic Zoaper'},{min:70,icon:'😈',name:'Team Duvel'},{min:50,icon:'🍺',name:'Halve laiter'},{min:30,icon:'🍽️',name:'Dagschotel'},{min:10,icon:'💧',name:'Spavela-inker'},{min:0,icon:'🥴',name:'0.0 slecht zoaperke'}]
export const rankFor=score=>RANKS.find(rank=>score>=rank.min)
export function distanceMetres(a,b){if(!a||!b||a.lat==null||b.lat==null)return null;const r=v=>v*Math.PI/180,dLat=r(b.lat-a.lat),dLng=r(b.lng-a.lng),h=Math.sin(dLat/2)**2+Math.cos(r(a.lat))*Math.cos(r(b.lat))*Math.sin(dLng/2)**2;return Math.round(6371000*2*Math.atan2(Math.sqrt(h),Math.sqrt(1-h)))}
export function bearing(a,b){if(!a||!b)return 0;const r=v=>v*Math.PI/180,y=Math.sin(r(b.lng-a.lng))*Math.cos(r(b.lat)),x=Math.cos(r(a.lat))*Math.sin(r(b.lat))-Math.sin(r(a.lat))*Math.cos(r(b.lat))*Math.cos(r(b.lng-a.lng));return(Math.atan2(y,x)*180/Math.PI+360)%360}
