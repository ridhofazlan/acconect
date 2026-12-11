function getLocation(latId,lngId){const msg=document.getElementById('location-message');if(!navigator.geolocation){if(msg)msg.textContent='Browser tidak mendukung GPS.';return}if(msg)msg.textContent='Meminta izin lokasi…';navigator.geolocation.getCurrentPosition(p=>{document.getElementById(latId).value=p.coords.latitude.toFixed(7);document.getElementById(lngId).value=p.coords.longitude.toFixed(7);if(msg)msg.textContent='Koordinat lokasi terisi.'},()=>{if(msg)msg.textContent='Lokasi tidak tersedia. Anda tetap dapat mengisi alamat manual.'},{enableHighAccuracy:true,timeout:10000})}
function locateAndSearch(){navigator.geolocation.getCurrentPosition(p=>{document.getElementById('search-lat').value=p.coords.latitude;document.getElementById('search-lng').value=p.coords.longitude;document.querySelector('.search-panel').requestSubmit()},()=>{const m=document.getElementById('location-message');if(m)m.textContent='Izin GPS ditolak. Masukkan wilayah pada kolom alamat.'},{enableHighAccuracy:true,timeout:10000})}
function toggleProof(select,id){const file=document.getElementById('proof'+id);if(file){file.classList.toggle('d-none',select.value!=='qris');file.required=select.value==='qris'}const qr=document.getElementById('qris'+id);if(qr)qr.classList.toggle('d-none',select.value!=='qris')}
document.addEventListener('DOMContentLoaded',()=>{if(typeof L==='undefined')return;const techMap=document.getElementById('tech-location-map');if(techMap){const a=parseFloat(techMap.dataset.lat),o=parseFloat(techMap.dataset.lng),has=Number.isFinite(a)&&Number.isFinite(o);const map=L.map(techMap).setView(has?[a,o]:[-6.2,106.8],has?13:10);L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',{maxZoom:19,attribution:'© OpenStreetMap'}).addTo(map);let marker=has?L.marker([a,o]).addTo(map):null;map.on('click',event=>{const p=event.latlng;document.getElementById('latitude').value=p.lat.toFixed(7);document.getElementById('longitude').value=p.lng.toFixed(7);if(marker)marker.setLatLng(p);else marker=L.marker(p).addTo(map);const message=document.getElementById('location-message');if(message)message.textContent='Koordinat lokasi dipilih dari peta.'})}const el=document.getElementById('map');if(!el)return;const lat=parseFloat(el.dataset.lat),lng=parseFloat(el.dataset.lng);const hasCenter=Number.isFinite(lat)&&Number.isFinite(lng);const map=L.map(el).setView(hasCenter?[lat,lng]:[-6.2,106.8],hasCenter?12:10);L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',{maxZoom:19,attribution:'© OpenStreetMap'}).addTo(map);const bounds=[];if(hasCenter){L.marker([lat,lng]).addTo(map).bindPopup('Lokasi Anda');bounds.push([lat,lng])}document.querySelectorAll('.map-marker').forEach(n=>{const a=parseFloat(n.dataset.lat),o=parseFloat(n.dataset.lng);if(Number.isFinite(a)&&Number.isFinite(o)){L.marker([a,o]).addTo(map).bindPopup(n.dataset.name);bounds.push([a,o])}});if(bounds.length>1)map.fitBounds(bounds,{padding:[25,25]})});

document.addEventListener('DOMContentLoaded',()=>{const total=document.getElementById('booking-total');const subtotal=document.getElementById('booking-subtotal');const fee=document.getElementById('booking-platform-fee');const summary=document.getElementById('booking-price-summary');const choices=Array.from(document.querySelectorAll('.booking-service-checkbox'));if(!total||!choices.length)return;const format=new Intl.NumberFormat('id-ID',{style:'currency',currency:'IDR',maximumFractionDigits:0});const error=document.getElementById('booking-services-error');const form=choices[0].closest('form');const update=()=>{let cents=0;let selected=false;choices.forEach(choice=>{if(choice.checked){selected=true;cents+=Math.round((Number.parseFloat(choice.dataset.price||'0')||0)*100)}const card=choice.closest('.booking-service-option');if(card)card.classList.toggle('is-selected',choice.checked)});if(!selected){if(subtotal)subtotal.textContent='Pilih layanan';total.textContent='Pilih layanan'}else{if(subtotal)subtotal.textContent=format.format(cents/100);if(fee)fee.textContent='Komisi ACConnect dihitung terpisah';total.textContent=format.format(cents/100)}if(error&&selected)error.hidden=true};choices.forEach(choice=>choice.addEventListener('change',update));if(form)form.addEventListener('submit',event=>{if(!choices.some(choice=>choice.checked)){event.preventDefault();if(error)error.hidden=false;choices[0].focus()}});update()});

let bookingLocationMap=null;
let bookingLocationMarker=null;
function setBookingLocation(lat,lng){
  const latitude=document.getElementById('booking-latitude');
  const longitude=document.getElementById('booking-longitude');
  const message=document.getElementById('booking-location-message');
  const preview=document.getElementById('booking-google-map-link');
  if(!latitude||!longitude)return;
  latitude.value=Number(lat).toFixed(7);
  longitude.value=Number(lng).toFixed(7);
  if(message)message.textContent=`Lokasi dipilih: ${latitude.value}, ${longitude.value}`;
  if(preview){preview.href=`https://www.google.com/maps/search/?api=1&query=${encodeURIComponent(`${latitude.value},${longitude.value}`)}`;preview.classList.remove('d-none')}
  if(bookingLocationMap){const point=[Number(lat),Number(lng)];bookingLocationMap.setView(point,16);if(bookingLocationMarker)bookingLocationMarker.setLatLng(point);else bookingLocationMarker=L.marker(point).addTo(bookingLocationMap)}
}
function captureBookingLocation(){
  const message=document.getElementById('booking-location-message');
  if(!navigator.geolocation){if(message)message.textContent='GPS tidak didukung browser ini. Ketuk titik lokasi langsung pada peta.';return}
  if(message)message.textContent='Meminta izin lokasi perangkat…';
  navigator.geolocation.getCurrentPosition(position=>setBookingLocation(position.coords.latitude,position.coords.longitude),()=>{if(message)message.textContent='Lokasi GPS tidak tersedia. Ketuk titik lokasi langsung pada peta.'},{enableHighAccuracy:true,timeout:15000,maximumAge:0});
}
document.addEventListener('DOMContentLoaded',()=>{
  if(typeof L==='undefined')return;
  const picker=document.getElementById('booking-location-map');
  if(picker){
    const lat=Number.parseFloat(picker.dataset.lat),lng=Number.parseFloat(picker.dataset.lng),hasLocation=Number.isFinite(lat)&&Number.isFinite(lng);
    bookingLocationMap=L.map(picker).setView(hasLocation?[lat,lng]:[-6.2,106.8],hasLocation?15:10);
    L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',{maxZoom:19,attribution:'© OpenStreetMap'}).addTo(bookingLocationMap);
    if(hasLocation)setBookingLocation(lat,lng);
    bookingLocationMap.on('click',event=>setBookingLocation(event.latlng.lat,event.latlng.lng));
    const form=picker.closest('form');
    if(form)form.addEventListener('submit',event=>{const latitude=document.getElementById('booking-latitude'),longitude=document.getElementById('booking-longitude');if(!latitude?.value||!longitude?.value){event.preventDefault();const message=document.getElementById('booking-location-message');if(message)message.textContent='Pilih titik lokasi servis di peta atau gunakan GPS sebelum mengirim pesanan.';picker.scrollIntoView({behavior:'smooth',block:'center'})}});
  }
  document.querySelectorAll('.booking-location-map[data-label]').forEach(element=>{
    const lat=Number.parseFloat(element.dataset.lat),lng=Number.parseFloat(element.dataset.lng);
    if(!Number.isFinite(lat)||!Number.isFinite(lng))return;
    const map=L.map(element,{scrollWheelZoom:false}).setView([lat,lng],16);
    L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',{maxZoom:19,attribution:'© OpenStreetMap'}).addTo(map);
    L.marker([lat,lng]).addTo(map).bindPopup(element.dataset.label||'Lokasi pelanggan').openPopup();
  });
});
