// SPDX-FileCopyrightText: 2010 Omat Holding B.V. <info@omat.nl>
// SPDX-FileCopyrightText: 2014 Sandro Knauß <knauss@kolabsys.com>
// SPDX-FileCopyrightText: 2023 Carl Schwan <carl@carlschwan.eu>
// SPDX-License-Identifier: LGPL-2.0-or-later

#pragma once

#include <KAccountAutoconfigServer>
#include <KMime/Types>
#include <MailTransport/Transport>
#include <QList>
#include <QString>
#include <QUrl>
#include <optional>
#include <variant>

class QDomElement;

struct Server {
    enum Type {
        IMAP,
        POP3,
        SMTP,
    };
    Type type;
    QString hostname;
    int port = -1;
    QString username;
    MailTransport::Transport::EnumEncryption socketType = MailTransport::Transport::SSL;
    MailTransport::Transport::EnumAuthenticationType authType = MailTransport::Transport::PLAIN;

    [[nodiscard]] QStringList tags() const;

    [[nodiscard]] static std::optional<Server> fromKAccountAutoconfigServer(const KAccountAutoconfigServer &element, const KMime::Types::AddrSpec &addrSpec);
};
QDebug operator<<(QDebug d, const Server &t);
Q_DECLARE_TYPEINFO(Server, Q_RELOCATABLE_TYPE);

struct GMailGroupware { };
struct DAVGroupware {
    QUrl &server;
};

using GroupwareServer = std::variant<GMailGroupware, DAVGroupware>;

struct EmailProvider {
    QStringList domains;
    QString displayName;
    QString shortDisplayName;

    QList<Server> imapServers;
    QList<Server> popServers;
    QList<Server> smtpServers;

    std::optional<GroupwareServer> groupware;
};
QDebug operator<<(QDebug d, const EmailProvider &t);
Q_DECLARE_TYPEINFO(EmailProvider, Q_RELOCATABLE_TYPE);
