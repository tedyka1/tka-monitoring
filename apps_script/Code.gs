/**
 * Google Apps Script – Monitoring SOH & SOC Aki Kereta
 *
 * Menerima data dari:
 *  1. ESP32 (sketch_may25a.ino)  -> sheet "DataLogger"
 *     ?tegangan=..&arus=..&suhu=..&soh=..&soc=..&status_soh=..&status_soc=..
 *  2. Aplikasi Flutter (Uji Coba) -> sheet "UjiCoba"
 *     ?mode=ujicoba&waktu=..&tegangan=..&multimeter=..&error_tegangan=..
 *      &suhu=..&thermogun=..&error_suhu=..&arus=..&soh=..&soc=..
 *      &status_soh=..&status_soc=..&catatan=..
 *
 * Cara pasang: lihat README.md bagian "Google Spreadsheet".
 */

// Kosongkan bila script dibuat dari menu Extensions > Apps Script di
// spreadsheet (container-bound). Isi dengan ID spreadsheet bila script
// berdiri sendiri (standalone).
const SPREADSHEET_ID = '';
const TIMEZONE = 'Asia/Jakarta';

const HEADER_LOGGER = [
  'Waktu', 'Tegangan (V)', 'Arus (A)', 'Suhu (°C)',
  'SOH (%)', 'SOC (%)', 'Status SOH', 'Status SOC',
];

const HEADER_UJI = [
  'Waktu Diterima', 'Waktu Uji', 'Tegangan Sensor (V)', 'Multimeter (V)',
  'Error Tegangan (%)', 'Suhu Sensor (°C)', 'Thermogun (°C)',
  'Error Suhu (%)', 'Arus (A)', 'SOH (%)', 'SOC (%)',
  'Status SOH', 'Status SOC', 'Catatan',
];

function doGet(e) {
  return handle_((e && e.parameter) || {});
}

function doPost(e) {
  let p = (e && e.parameter) || {};
  if (e && e.postData && e.postData.contents) {
    try {
      p = Object.assign({}, p, JSON.parse(e.postData.contents));
    } catch (err) {
      // bukan JSON, pakai parameter form
    }
  }
  return handle_(p);
}

function handle_(p) {
  const lock = LockService.getScriptLock();
  lock.waitLock(15000);
  try {
    const ss = SPREADSHEET_ID
      ? SpreadsheetApp.openById(SPREADSHEET_ID)
      : SpreadsheetApp.getActiveSpreadsheet();
    const now = Utilities.formatDate(new Date(), TIMEZONE, 'dd/MM/yyyy HH:mm:ss');

    if (p.mode === 'ujicoba') {
      const sh = getSheet_(ss, 'UjiCoba', HEADER_UJI);
      sh.appendRow([
        now, p.waktu || '',
        num_(p.tegangan), num_(p.multimeter), num_(p.error_tegangan),
        num_(p.suhu), num_(p.thermogun), num_(p.error_suhu),
        num_(p.arus), num_(p.soh), num_(p.soc),
        p.status_soh || '', p.status_soc || '', p.catatan || '',
      ]);
      updateMape_(ss);
    } else {
      const sh = getSheet_(ss, 'DataLogger', HEADER_LOGGER);
      sh.appendRow([
        now,
        num_(p.tegangan), num_(p.arus), num_(p.suhu),
        num_(p.soh), num_(p.soc),
        p.status_soh || '', p.status_soc || '',
      ]);
    }
    return json_({ status: 'ok' });
  } catch (err) {
    return json_({ status: 'error', message: String(err) });
  } finally {
    lock.releaseLock();
  }
}

/** Ambil sheet; buat beserta header bila belum ada. */
function getSheet_(ss, name, header) {
  let sh = ss.getSheetByName(name);
  if (!sh) {
    sh = ss.insertSheet(name);
  }
  if (sh.getLastRow() === 0) {
    sh.appendRow(header);
    sh.getRange(1, 1, 1, header.length)
      .setFontWeight('bold')
      .setBackground('#003FBC')
      .setFontColor('#FFFFFF');
    sh.setFrozenRows(1);
  }
  return sh;
}

/** Sheet "Ringkasan" berisi jumlah data dan MAPE (dibuat sekali). */
function updateMape_(ss) {
  if (ss.getSheetByName('Ringkasan')) return;
  const sh = ss.insertSheet('Ringkasan');
  sh.getRange('A1:B4').setValues([
    ['Ringkasan Uji Coba', 'Nilai'],
    ['Jumlah data', '=COUNTA(UjiCoba!A2:A)'],
    ['MAPE Tegangan (%)', '=IFERROR(AVERAGE(UjiCoba!E2:E),"-")'],
    ['MAPE Suhu (%)', '=IFERROR(AVERAGE(UjiCoba!H2:H),"-")'],
  ]);
  sh.getRange('A1:B1').setFontWeight('bold')
    .setBackground('#003FBC').setFontColor('#FFFFFF');
  sh.autoResizeColumn(1);
}

function num_(v) {
  if (v === undefined || v === null || v === '') return '';
  const n = Number(String(v).replace(',', '.'));
  return isNaN(n) ? v : n;
}

function json_(obj) {
  return ContentService
    .createTextOutput(JSON.stringify(obj))
    .setMimeType(ContentService.MimeType.JSON);
}

/** Jalankan sekali dari editor untuk menguji tanpa ESP32/aplikasi. */
function tesManual() {
  handle_({ tegangan: '25.49', arus: '0.12', suhu: '27.9', soh: '100', soc: '100',
            status_soh: 'SANGAT_BAIK', status_soc: 'FULL' });
  handle_({ mode: 'ujicoba', waktu: 'tes', tegangan: '25.49', multimeter: '25.8',
            error_tegangan: '1.20', suhu: '36.4', thermogun: '32.3', error_suhu: '12.69',
            soh: '100', soc: '100', status_soh: 'SANGAT_BAIK', status_soc: 'FULL',
            catatan: 'uji manual' });
}
