module.exports = async () => {
  const fecha = window.moment().format("DD-MM-YYYY");

  const archivos = [
    "Problems/Problems.md",
    "Daily progress/Daily progress.md"
  ];

  for (let ruta of archivos) {
    let file = app.vault.getAbstractFileByPath(ruta);

    if (file) {
      let contenido = await app.vault.read(file);

      // SIEMPRE agrega la fecha (sin validar)
      contenido += `\n[[${fecha}]]`;

      await app.vault.modify(file, contenido);
    }
  }
};