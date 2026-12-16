// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'CheckScan';

  @override
  String get tabHome => 'Главная';

  @override
  String get tabHistory => 'История';

  @override
  String get onboard1Title => 'Чеки всегда под рукой';

  @override
  String get onboard1Body =>
      'Сканируйте QR на чеке — сохраним покупки и список товаров.';

  @override
  String get onboard2Title => 'Статистика по покупкам';

  @override
  String get onboard2Body =>
      'По отсканированным чекам видно, сколько и в каких магазинах уходит денег.';

  @override
  String get onboard3Title => 'Нужен доступ к камере';

  @override
  String get onboard3Body =>
      'Камера используется только чтобы считать QR на чеке.';

  @override
  String get next => 'Далее';

  @override
  String get allowCamera => 'Разрешить камеру';

  @override
  String get notNow => 'Не сейчас';

  @override
  String get homeTitle => 'Главная';

  @override
  String get historyTitle => 'История';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get receiptTitle => 'Чек';

  @override
  String get emptyHomeTitle => 'Пока нет статистики';

  @override
  String get emptyHomeBody =>
      'Отсканируйте первый чек — появятся цены, траты зря, темп и магазины.';

  @override
  String get emptyHistoryTitle => 'Пока нет чеков';

  @override
  String get emptyHistoryBody =>
      'Нажмите круглую кнопку внизу и наведите камеру на QR или добавьте чек вручную через «+».';

  @override
  String get spent => 'Потрачено';

  @override
  String get receiptCount => 'Чеков';

  @override
  String get previousPeriod => 'Предыдущий период';

  @override
  String get nextPeriod => 'Следующий период';

  @override
  String get emptyPeriodTitle => 'Нет чеков за этот месяц';

  @override
  String get emptyPeriodBody => 'Смените период или отсканируйте чек.';

  @override
  String itemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count товара',
      many: '$count товаров',
      few: '$count товара',
      one: '$count товар',
    );
    return '$_temp0';
  }

  @override
  String get providerSecrets => 'Провайдеры';

  @override
  String providerToken(String label) {
    return 'Токен ($label)';
  }

  @override
  String get providerTokenHint =>
      'Нужен, чтобы подгружать состав чека. Без него сохранится только сумма из QR.';

  @override
  String get integrations => 'Интеграции';

  @override
  String get soon => 'Скоро';

  @override
  String get integration1c => '1С';

  @override
  String get integrationExport => 'Экспорт чеков';

  @override
  String get exportEmpty => 'Нет чеков для экспорта';

  @override
  String get exportFailed => 'Не удалось экспортировать';

  @override
  String get exportShareSubject => 'Чеки CheckScan';

  @override
  String get receiptImportTitle => 'Импорт чеков из JSONL';

  @override
  String get receiptImportEmpty => 'В файле нет чеков';

  @override
  String get receiptImportFailed => 'Не удалось импортировать чеки';

  @override
  String receiptImportInvalidLine(int line) {
    return 'Не удалось прочитать чек в строке $line. Чеки не импортированы.';
  }

  @override
  String receiptImportResult(int added, int skipped) {
    return 'Добавлено: $added. Уже есть: $skipped.';
  }

  @override
  String get integrationCloud => 'Облако';

  @override
  String get aimQr => 'Наведите на QR-код чека';

  @override
  String get progressGeneric => 'Ищем формат чека';

  @override
  String get progressLoading => 'Получаем данные чека';

  @override
  String get unknownTitle => 'Формат не поддерживается';

  @override
  String get unknownBody => 'Этот QR не похож на чек.';

  @override
  String get gotIt => 'Понятно';

  @override
  String get parseErrorTitle => 'Не удалось прочитать чек';

  @override
  String get parseErrorBody =>
      'Данные чека сейчас недоступны. Можно повторить.';

  @override
  String get loadErrorBody =>
      'Не удалось загрузить данные. Перезапустите приложение.';

  @override
  String get unavailableTitle => 'Сервис недоступен';

  @override
  String get rateLimitedTitle => 'Слишком много запросов';

  @override
  String get needsSecretTitle => 'Нужен токен';

  @override
  String get close => 'Закрыть';

  @override
  String get cancel => 'Отмена';

  @override
  String get deleteReceipt => 'Удалить';

  @override
  String get deleteReceiptTitle => 'Удалить чек?';

  @override
  String get deleteReceiptBody => 'Чек исчезнет из истории и статистики.';

  @override
  String get refreshReceipt => 'Обновить данные';

  @override
  String get receiptActions => 'Ещё';

  @override
  String get copyReceiptItems => 'Копировать позиции';

  @override
  String get receiptItemsCopied => 'Позиции скопированы';

  @override
  String get copyReceiptItemsFailed => 'Не удалось скопировать позиции';

  @override
  String get refreshPending => 'Догрузить состав';

  @override
  String get refreshPendingDone => 'Состав обновлён';

  @override
  String get missingItemsHint => 'Нет состава с сервера';

  @override
  String get noItemsBanner => 'В чеке нет товаров';

  @override
  String get galleryNoQr => 'На фото не удалось найти QR-код чека.';

  @override
  String get openSettings => 'Открыть настройки';

  @override
  String get cameraDenied =>
      'Нет доступа к камере. Разрешите её в настройках системы.';

  @override
  String get itemsSection => 'Товары';

  @override
  String get metadataSection => 'Метаданные';

  @override
  String get metaTaxId => 'ИНН';

  @override
  String get metaReceiptType => 'Тип';

  @override
  String get metaReceiptId => 'ID';

  @override
  String get metaQr => 'QR';

  @override
  String get metaReceiptTypeSale => 'Покупка';

  @override
  String get metaReceiptTypeRefund => 'Возврат';

  @override
  String get metaYes => 'Да';

  @override
  String get metaNo => 'Нет';

  @override
  String qtyPrice(String qty, String price) {
    return '$qty × $price';
  }

  @override
  String get merchantName => 'Название';

  @override
  String get productTags => 'Теги';

  @override
  String get save => 'Сохранить';

  @override
  String get merchantsTitle => 'Магазины';

  @override
  String get merchantNetwork => 'Сеть';

  @override
  String get merchantNoNetwork => 'Без сети';

  @override
  String get merchantAliases => 'Как в чеке';

  @override
  String get addAlias => 'Добавить название';

  @override
  String get merchantsBlock => 'Магазины';

  @override
  String merchantsWithoutNetwork(int count) {
    return '$count без сети';
  }

  @override
  String get addReceipt => 'Добавить чек';

  @override
  String get editReceipt => 'Изменить';

  @override
  String get manualTitleNew => 'Новый чек';

  @override
  String get manualTitleEdit => 'Изменить чек';

  @override
  String get manualMerchant => 'Магазин или продавец';

  @override
  String get manualDate => 'Дата и время';

  @override
  String get manualCurrency => 'Валюта';

  @override
  String get manualItems => 'Позиции';

  @override
  String get manualAddItem => 'Добавить позицию';

  @override
  String get manualRemoveItem => 'Удалить позицию';

  @override
  String get manualItemName => 'Название';

  @override
  String get manualItemQty => 'Кол-во';

  @override
  String get manualItemPrice => 'Цена';

  @override
  String get manualTotal => 'Итого';

  @override
  String get manualInvalidTotal => 'Укажите сумму больше нуля';

  @override
  String get manualInvalidItem => 'У позиции нужны название и цена';

  @override
  String get manualProviderLabel => 'Вручную';

  @override
  String get currenciesTitle => 'Валюты';

  @override
  String get currenciesHint =>
      'Порядок вкладок на главной и выбор валюты в ручном чеке. Валюты из последних чеков подставляются сами, если их нет в списке.';

  @override
  String get currenciesAddTitle => 'Добавить валюту';

  @override
  String get currenciesRemove => 'Убрать';

  @override
  String get currenciesFromReceipts => 'Из последних чеков';

  @override
  String get currencyInvalid =>
      'Код валюты — три латинские буквы, например EUR';

  @override
  String get merchantsEmptyBody => 'Магазины появятся из чеков.';
}
