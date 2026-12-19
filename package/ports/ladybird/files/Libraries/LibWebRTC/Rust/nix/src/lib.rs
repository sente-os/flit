/*
 * Copyright (c) 2026-present, the Ladybird developers.
 *
 * SPDX-License-Identifier: BSD-2-Clause
 */

//! The network's interfaces, as webrtc-util asks the nix crate for them. The version of nix it asks does not build for
//! Haiku, so this takes its place there.

#![allow(unsafe_code)]

pub mod sys {
    pub mod socket {
        use std::net::Ipv6Addr;

        #[derive(Clone, Copy, Debug, PartialEq, Eq)]
        pub enum AddressFamily {
            Inet,
            Inet6,
        }

        pub trait SockaddrLike {
            fn family(&self) -> Option<AddressFamily>;
        }

        #[derive(Clone, Copy, Debug)]
        pub struct SockaddrIn {
            pub(crate) ip: u32,
            pub(crate) port: u16,
        }

        impl SockaddrIn {
            pub fn ip(&self) -> u32 {
                self.ip
            }
            pub fn port(&self) -> u16 {
                self.port
            }
        }

        #[derive(Clone, Copy, Debug)]
        pub struct SockaddrIn6 {
            pub(crate) ip: Ipv6Addr,
            pub(crate) port: u16,
            pub(crate) flowinfo: u32,
            pub(crate) scope_id: u32,
        }

        impl SockaddrIn6 {
            pub fn ip(&self) -> Ipv6Addr {
                self.ip
            }
            pub fn port(&self) -> u16 {
                self.port
            }
            pub fn flowinfo(&self) -> u32 {
                self.flowinfo
            }
            pub fn scope_id(&self) -> u32 {
                self.scope_id
            }
        }

        #[derive(Clone, Copy, Debug)]
        pub enum SockaddrStorage {
            V4(SockaddrIn),
            V6(SockaddrIn6),
        }

        impl SockaddrStorage {
            pub fn as_sockaddr_in(&self) -> Option<&SockaddrIn> {
                match self {
                    Self::V4(address) => Some(address),
                    Self::V6(_) => None,
                }
            }
            pub fn as_sockaddr_in6(&self) -> Option<&SockaddrIn6> {
                match self {
                    Self::V4(_) => None,
                    Self::V6(address) => Some(address),
                }
            }

            /// # Safety
            /// The pointer is null, or is to an address as long as its family's are.
            pub(crate) unsafe fn read(address: *const libc::sockaddr) -> Option<Self> {
                if address.is_null() {
                    return None;
                }
                // SAFETY: It is not null, and every address starts with its family.
                match i32::from(unsafe { (*address).sa_family }) {
                    libc::AF_INET => {
                        // SAFETY: The caller's, for this family.
                        let address = unsafe { address.cast::<libc::sockaddr_in>().read_unaligned() };
                        Some(Self::V4(SockaddrIn {
                            ip: u32::from_be(address.sin_addr.s_addr),
                            port: u16::from_be(address.sin_port),
                        }))
                    }
                    libc::AF_INET6 => {
                        // SAFETY: The caller's, for this family.
                        let address = unsafe { address.cast::<libc::sockaddr_in6>().read_unaligned() };
                        Some(Self::V6(SockaddrIn6 {
                            ip: Ipv6Addr::from(address.sin6_addr.s6_addr),
                            port: u16::from_be(address.sin6_port),
                            flowinfo: address.sin6_flowinfo,
                            scope_id: address.sin6_scope_id,
                        }))
                    }
                    _ => None,
                }
            }
        }

        impl SockaddrLike for SockaddrStorage {
            fn family(&self) -> Option<AddressFamily> {
                Some(match self {
                    Self::V4(_) => AddressFamily::Inet,
                    Self::V6(_) => AddressFamily::Inet6,
                })
            }
        }
    }
}

pub mod ifaddrs {
    use crate::sys::socket::SockaddrStorage;
    use std::ffi::CStr;
    use std::io;

    pub struct InterfaceAddress {
        pub interface_name: String,
        pub address: Option<SockaddrStorage>,
        pub netmask: Option<SockaddrStorage>,
        pub broadcast: Option<SockaddrStorage>,
        pub destination: Option<SockaddrStorage>,
    }

    pub fn getifaddrs() -> io::Result<std::vec::IntoIter<InterfaceAddress>> {
        let mut first = std::ptr::null_mut();
        // SAFETY: It is given where to put the list, which is freed below once it is read.
        if unsafe { libc::getifaddrs(&raw mut first) } != 0 {
            return Err(io::Error::last_os_error());
        }
        let mut found = Vec::new();
        let mut next = first;
        while !next.is_null() {
            // SAFETY: The system made the list, whose end is null, and each address in it is whole or null.
            unsafe {
                let entry = &*next;
                let flags = entry.ifa_flags.cast_signed();
                let other = SockaddrStorage::read(entry.ifa_dstaddr);
                found.push(InterfaceAddress {
                    interface_name: CStr::from_ptr(entry.ifa_name).to_string_lossy().into_owned(),
                    address: SockaddrStorage::read(entry.ifa_addr),
                    netmask: SockaddrStorage::read(entry.ifa_netmask),
                    broadcast: other.filter(|_| flags & libc::IFF_BROADCAST != 0),
                    destination: other.filter(|_| flags & libc::IFF_POINTOPOINT != 0),
                });
                next = entry.ifa_next;
            }
        }
        // SAFETY: The list is the system's, and nothing read from it is kept.
        unsafe { libc::freeifaddrs(first) };
        Ok(found.into_iter())
    }
}
