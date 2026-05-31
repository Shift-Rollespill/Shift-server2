const MONTH_NAMES = [
  'Januar',
  'Februar',
  'Mars',
  'April',
  'Mai',
  'Juni',
  'Juli',
  'August',
  'September',
  'Oktober',
  'November',
  'Desember',
];

function getFormattedDate(date, preformattedDate = false, hideYear = false) {
  const day = date.getDate();
  const month = MONTH_NAMES[date.getMonth()];
  const year = date.getFullYear();
  const hours = date.getHours();
  const minutes = date.getMinutes().toString().padStart(2, '0');

  if (preformattedDate) {
    return `${preformattedDate} kl. ${hours}:${minutes}`;
  }

  if (hideYear) {
    return `${day}. ${month} kl. ${hours}:${minutes}`;
  }

  return `${day}. ${month} ${year} kl. ${hours}:${minutes}`;
}

export function timeAgo(dateParam) {
  if (!dateParam) {
    return 'Ukjent';
  }

  let date;
  try {
    date = typeof dateParam === 'object' ? dateParam : new Date(dateParam);
  } catch (e) {
    return 'Ugyldig dato';
  }

  if (isNaN(date)) {
    return 'Ugyldig dato';
  }

  const DAY_IN_MS = 86400000;
  const today = new Date();
  const yesterday = new Date(today - DAY_IN_MS);
  const seconds = Math.round((today - date) / 1000);
  const minutes = Math.round(seconds / 60);
  const isToday = today.toDateString() === date.toDateString();
  const isYesterday = yesterday.toDateString() === date.toDateString();
  const isThisYear = today.getFullYear() === date.getFullYear();

  if (seconds < 5) {
    return 'Akkurat nå';
  } else if (seconds < 60) {
    return `${seconds} Sekunder siden`;
  } else if (seconds < 90) {
    return 'For et øyeblikk siden';
  } else if (minutes < 60) {
    return `${minutes} Minutter siden`;
  } else if (isToday) {
    return getFormattedDate(date, 'I dag');
  } else if (isYesterday) {
    return getFormattedDate(date, 'I går');
  } else if (isThisYear) {
    return getFormattedDate(date, false, true);
  }

  return getFormattedDate(date);
}
