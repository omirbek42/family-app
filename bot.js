// Telegram бот для напоминаний о приёмах врачей
// Запуск: node bot.js
// GitHub Actions запускает этот скрипт каждый день в 00:00 UTC

const TOKEN = process.env.TELEGRAM_TOKEN || '8975727878:AAFcLkNfIbBuFHXmgi9iAzT5ATzde88U2oc';
const DAYS_BEFORE = 3;

// Члены семьи и их Telegram ID
const FAMILY = [
  {
    name: 'Папа',
    telegramId: '849671416',
    appointments: [
      { doctor: 'Кардиолог',  date: '2026-06-25', time: '14:00' },
      { doctor: 'Терапевт',   date: '2026-06-28', time: '11:00' },
      { doctor: 'УЗИ сердца', date: '2026-07-02', time: '10:00' },
    ],
  },
  {
    name: 'Мама',
    telegramId: null, // Получить через @userinfobot
    appointments: [
      { doctor: 'Гинеколог', date: '2026-06-26', time: '15:00' },
      { doctor: 'Терапевт',  date: '2026-06-30', time: '10:00' },
    ],
  },
  {
    name: 'Сын',
    telegramId: null, // Получить через @userinfobot
    appointments: [
      { doctor: 'Терапевт (диспансеризация)', date: '2026-07-03', time: '14:00' },
    ],
  },
  {
    name: 'Дочка',
    telegramId: null, // Получить через @userinfobot
    appointments: [
      { doctor: 'Офтальмолог', date: '2026-07-05', time: '13:00' },
    ],
  },
];

async function sendMessage(chatId, text) {
  const url = `https://api.telegram.org/bot${TOKEN}/sendMessage`;
  const body = JSON.stringify({ chat_id: chatId, text, parse_mode: 'HTML' });

  const res = await fetch(url, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body,
  });

  const data = await res.json();
  if (!data.ok) {
    console.error(`❌ Ошибка отправки для ${chatId}:`, data.description);
  } else {
    console.log(`✅ Отправлено для chat_id=${chatId}`);
  }
}

function formatDate(dateStr) {
  const d = new Date(dateStr);
  return d.toLocaleDateString('ru-RU', { day: 'numeric', month: 'long', year: 'numeric' });
}

async function checkAndNotify() {
  const today = new Date();
  today.setHours(0, 0, 0, 0);

  console.log(`📅 Проверка напоминаний на ${today.toLocaleDateString('ru-RU')}...`);

  let sent = 0;

  for (const member of FAMILY) {
    if (!member.telegramId) {
      console.log(`⚠️  ${member.name}: Telegram ID не указан — пропускаем`);
      continue;
    }

    for (const appt of member.appointments) {
      const apptDate = new Date(appt.date);
      apptDate.setHours(0, 0, 0, 0);
      const diffDays = Math.round((apptDate - today) / 86400000);

      if (diffDays === DAYS_BEFORE) {
        const text =
`❤️ <b>Напоминание о приёме врача!</b>

👤 <b>${member.name}</b>
🏥 <b>Врач:</b> ${appt.doctor}
📅 <b>Дата:</b> ${formatDate(appt.date)}
🕐 <b>Время:</b> ${appt.time}

⏰ До приёма осталось <b>${DAYS_BEFORE} дня</b>

Не забудьте подготовить документы и результаты анализов!`;

        console.log(`🔔 Отправляем напоминание: ${member.name} → ${appt.doctor} (${appt.date})`);
        await sendMessage(member.telegramId, text);
        sent++;
      }
    }
  }

  if (sent === 0) {
    console.log('ℹ️  Сегодня напоминаний нет.');
  } else {
    console.log(`✅ Отправлено ${sent} напоминаний.`);
  }
}

// Запуск
checkAndNotify().catch(err => {
  console.error('💥 Критическая ошибка:', err);
  process.exit(1);
});
