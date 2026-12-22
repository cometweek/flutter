const nicknameMin = 2;
const nicknameMax = 12;

/// 닉네임 입력칸에 넣을 수 있는 최대 글자 수(검사는 [nicknameMax]로 한다).
const nicknameInputMax = 24;

class RegisterService {
  /// 앞뒤 공백을 뺀 닉네임이 2~12자이면 null, 아니면 오류 문구를 돌려준다.
  /// 이모지처럼 두 칸짜리 글자도 한 글자로 센다.
  String? validateNickname(String raw) {
    final length = raw.trim().runes.length;
    if (length < nicknameMin) return '닉네임은 $nicknameMin자 이상이어야 해요.';
    if (length > nicknameMax) return '닉네임은 $nicknameMax자 이하여야 해요.';
    return null;
  }
}
